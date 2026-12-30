package dev.airremote.app

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHidDevice
import android.bluetooth.BluetoothHidDeviceAppQosSettings
import android.bluetooth.BluetoothHidDeviceAppSdpSettings
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Makes the phone a Bluetooth HID device (keyboard, mouse and gamepad) and
 * exposes it to Dart over `airremote/hid` and `airremote/hid/scan`.
 */
@SuppressLint("MissingPermission") // Checked in prepare() before any call.
class HidController(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val PERMISSION_REQUEST = 4201
        const val VISIBLE_REQUEST = 4202

        /** How long the phone stays visible to laptops looking for it. */
        const val VISIBLE_SECONDS = 120
        private const val CONNECT_TIMEOUT_MS = 15_000L
        private val A2DP_SOURCE: java.util.UUID =
            java.util.UUID.fromString("0000110A-0000-1000-8000-00805F9B34FB")
    }

    private val main = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private val adapter: BluetoothAdapter? =
        (activity.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager?)?.adapter

    private var hid: BluetoothHidDevice? = null
    private var registered = false
    private var host: BluetoothDevice? = null
    private var connected = false

    private val pendingRegister = mutableListOf<MethodChannel.Result>()
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPairing: MethodChannel.Result? = null
    private var pendingBond: MethodChannel.Result? = null
    private var pendingConnect: MethodChannel.Result? = null
    private var pendingVisible: MethodChannel.Result? = null

    /** Hosts that connected by themselves, for example a laptop pairing. */
    private var incomingSink: EventChannel.EventSink? = null

    /** Addresses of hosts that ended a working connection themselves. */
    private var droppedSink: EventChannel.EventSink? = null

    private var scanSink: EventChannel.EventSink? = null
    private val found = linkedMapOf<String, BluetoothDevice>()
    private var pairingReceiverRegistered = false

    // Uncategorized rather than "keyboard and mouse combo": some TVs
    // (Android TV, webOS) refuse or drop a combo that also carries a
    // gamepad and media keys. The report descriptor still says what each
    // report is, so laptops see the same keyboard, mouse and gamepad.
    private val sdp = BluetoothHidDeviceAppSdpSettings(
        "AirRemote",
        "Bluetooth HID Device",
        "AirRemote",
        BluetoothHidDevice.SUBCLASS2_UNCATEGORIZED,
        HidDescriptor.BYTES,
    )

    // Asks the host for a steady 10 ms slot for our reports. Without it the
    // host picks its own interrupt-channel timing, which some TVs set so
    // loose that the link is dropped or input lags.
    private val outQos = BluetoothHidDeviceAppQosSettings(
        BluetoothHidDeviceAppQosSettings.SERVICE_BEST_EFFORT,
        800, // bytes per second: plenty for ~100 small reports a second
        9, // burst allowance, including HID framing
        0, // no peak bandwidth needed
        10_000, // latency, in microseconds
        BluetoothHidDeviceAppQosSettings.MAX,
    )

    init {
        MethodChannel(messenger, "airremote/hid").setMethodCallHandler(this)
        EventChannel(messenger, "airremote/hid/scan").setStreamHandler(this)
        EventChannel(messenger, "airremote/hid/dropped").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    droppedSink = events
                }

                override fun onCancel(arguments: Any?) {
                    droppedSink = null
                }
            },
        )
        EventChannel(messenger, "airremote/hid/incoming").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    incomingSink = events
                }

                override fun onCancel(arguments: Any?) {
                    incomingSink = null
                }
            },
        )
    }

    // ---------------------------------------------------------------- methods

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "prepare" -> prepare(result)
            "requestPairing" -> requestPairing(call.argument<String>("address")!!, result)
            "confirmPairing" -> confirmPairing(result)
            "disconnect" -> disconnect(result)
            "openBluetoothSettings" -> openBluetoothSettings(result)
            "makeVisible" -> makeVisible(result)
            "sendReport" -> sendReport(
                call.argument<Int>("id")!!,
                call.argument<ByteArray>("data")!!,
                result,
            )
            else -> result.notImplemented()
        }
    }

    /**
     * Opens the phone's Bluetooth settings. Since Android 13 an app may not
     * switch Bluetooth off and on itself, so the user does it there.
     */
    private fun openBluetoothSettings(result: MethodChannel.Result) {
        activity.startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
        result.success(null)
    }

    /**
     * Asks Android to make the phone visible for [VISIBLE_SECONDS], in a
     * small dialog over the app. Answers with the phone's Bluetooth name,
     * or an error when the user says no.
     */
    private fun makeVisible(result: MethodChannel.Result) {
        pendingVisible?.error("visible", "Replaced by a newer request", null)
        pendingVisible = result
        val intent = Intent(BluetoothAdapter.ACTION_REQUEST_DISCOVERABLE)
            .putExtra(BluetoothAdapter.EXTRA_DISCOVERABLE_DURATION, VISIBLE_SECONDS)
        activity.startActivityForResult(intent, VISIBLE_REQUEST)
    }

    /** The answer to [makeVisible]: the seconds granted, or cancelled. */
    fun onVisibleResult(resultCode: Int) {
        val result = pendingVisible ?: return
        pendingVisible = null
        if (resultCode == Activity.RESULT_CANCELED) {
            result.error("visible", "Not allowed to be visible", null)
        } else {
            result.success(adapter?.name ?: "")
        }
    }

    private fun requiredPermissions(): List<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            listOf(
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_ADVERTISE,
            )
        } else {
            listOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun prepare(result: MethodChannel.Result) {
        if (adapter == null) {
            result.error("unavailable", "This device has no Bluetooth", null)
            return
        }
        val missing = requiredPermissions().filter {
            activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isNotEmpty()) {
            pendingPermission = result
            activity.requestPermissions(missing.toTypedArray(), PERMISSION_REQUEST)
            return
        }
        register(result)
    }

    fun onPermissionsResult(granted: Boolean) {
        val result = pendingPermission ?: return
        pendingPermission = null
        if (granted) register(result) else result.error("permission", "Bluetooth permission denied", null)
    }

    private fun register(result: MethodChannel.Result) {
        val adapter = adapter!!
        if (!adapter.isEnabled) {
            result.error("disabled", "Bluetooth is off", null)
            return
        }
        if (registered) {
            result.success(null)
            return
        }
        pendingRegister.add(result)
        if (hid != null || pendingRegister.size > 1) return
        val ok = adapter.getProfileProxy(activity, object : BluetoothProfile.ServiceListener {
            override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
                val device = proxy as BluetoothHidDevice
                hid = device
                device.registerApp(sdp, null, outQos, executor, callback)
            }

            override fun onServiceDisconnected(profile: Int) {
                hid = null
                registered = false
                connected = false
            }
        }, BluetoothProfile.HID_DEVICE)
        if (!ok) failRegister("This device does not support the HID device profile")
    }

    private fun failRegister(message: String) {
        val waiting = pendingRegister.toList()
        pendingRegister.clear()
        waiting.forEach { it.error("register", message, null) }
    }

    private val callback = object : BluetoothHidDevice.Callback() {
        override fun onAppStatusChanged(pluggedDevice: BluetoothDevice?, registered: Boolean) {
            main.post {
                this@HidController.registered = registered
                if (registered) {
                    val waiting = pendingRegister.toList()
                    pendingRegister.clear()
                    waiting.forEach { it.success(null) }
                } else {
                    failRegister("Could not register as a HID device")
                }
            }
        }

        override fun onConnectionStateChanged(device: BluetoothDevice, state: Int) {
            main.post {
                when (state) {
                    BluetoothProfile.STATE_CONNECTED -> {
                        host = device
                        connected = true
                        val asked = pendingConnect
                        pendingConnect = null
                        if (asked != null) {
                            asked.success(null)
                        } else {
                            // Nobody asked: the laptop or TV connected by
                            // itself, after finding the phone.
                            incomingSink?.success(device.toMap())
                        }
                    }
                    BluetoothProfile.STATE_DISCONNECTED -> {
                        // A working connection the app did not end: the host
                        // closed it (disconnect() clears `connected` first).
                        if (device == host && connected) {
                            droppedSink?.success(device.address)
                        }
                        if (device == host) connected = false
                        pendingConnect?.error("connect", "The laptop refused the connection", null)
                        pendingConnect = null
                    }
                }
            }
        }
    }

    private fun requestPairing(address: String, result: MethodChannel.Result) {
        val adapter = adapter ?: return result.error("unavailable", "No Bluetooth", null)
        adapter.cancelDiscovery()
        val device = adapter.getRemoteDevice(address)
        host = device
        if (device.bondState == BluetoothDevice.BOND_BONDED) {
            result.success(null)
            return
        }
        pendingPairing = result
        registerPairingReceiver()
        if (!device.createBond()) {
            pendingPairing = null
            result.error("pair", "Could not start pairing", null)
        }
    }

    private fun confirmPairing(result: MethodChannel.Result) {
        val device = host ?: return result.error("pair", "No laptop selected", null)
        if (connected) {
            result.success(null)
            return
        }
        if (device.bondState == BluetoothDevice.BOND_BONDED) {
            connect(device, result)
        } else {
            pendingBond = result
            registerPairingReceiver()
        }
    }

    private fun connect(device: BluetoothDevice, result: MethodChannel.Result) {
        val hid = hid ?: return result.error("register", "HID device not registered", null)
        if (!hid.connect(device)) {
            result.error("connect", "Could not connect to the laptop", null)
            return
        }
        pendingConnect = result
        main.postDelayed({
            if (pendingConnect === result) {
                pendingConnect = null
                result.error("timeout", "The laptop did not answer", null)
            }
        }, CONNECT_TIMEOUT_MS)
    }

    private fun disconnect(result: MethodChannel.Result) {
        pendingPairing = null
        pendingBond = null
        pendingConnect = null
        host?.let { hid?.disconnect(it) }
        connected = false
        result.success(null)
    }

    private fun sendReport(id: Int, data: ByteArray, result: MethodChannel.Result) {
        val device = host
        val hid = hid
        if (!connected || device == null || hid == null) {
            result.success(false)
            return
        }
        result.success(hid.sendReport(device, id, data))
    }

    // --------------------------------------------------------------- pairing

    private val pairingReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val device = intent.device() ?: return
            if (device.address != host?.address) return
            when (intent.action) {
                BluetoothDevice.ACTION_PAIRING_REQUEST -> {
                    val key = intent.getIntExtra(BluetoothDevice.EXTRA_PAIRING_KEY, -1)
                    pendingPairing?.success(if (key >= 0) "%06d".format(key) else null)
                    pendingPairing = null
                }
                BluetoothDevice.ACTION_BOND_STATE_CHANGED -> {
                    when (intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, -1)) {
                        BluetoothDevice.BOND_BONDED -> {
                            pendingPairing?.success(null)
                            pendingPairing = null
                            pendingBond?.let {
                                pendingBond = null
                                connect(device, it)
                            }
                        }
                        BluetoothDevice.BOND_NONE -> {
                            pendingPairing?.error("pair", "Pairing failed", null)
                            pendingPairing = null
                            pendingBond?.error("pair", "Pairing failed", null)
                            pendingBond = null
                        }
                    }
                }
            }
        }
    }

    private fun registerPairingReceiver() {
        if (pairingReceiverRegistered) return
        val filter = IntentFilter(BluetoothDevice.ACTION_PAIRING_REQUEST).apply {
            addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
        }
        activity.registerSystemReceiver(pairingReceiver, filter)
        pairingReceiverRegistered = true
    }

    // ------------------------------------------------------------------ scan

    private val scanReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            // Android ends a discovery after about 12 s; keep looking for as
            // long as the find page listens.
            if (intent.action == BluetoothAdapter.ACTION_DISCOVERY_FINISHED) {
                if (scanSink != null) adapter?.startDiscovery()
                return
            }
            val device = intent.device() ?: return
            if (!device.isHost()) return
            found[device.address] = device
            emitScan()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        scanSink = events
        // Only what discovery really finds: a paired device that is off or out
        // of range must not look nearby. Paired ones connect from their tile.
        found.clear()
        emitScan()
        val filter = IntentFilter(BluetoothDevice.ACTION_FOUND).apply {
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        activity.registerSystemReceiver(scanReceiver, filter)
        adapter?.startDiscovery()
    }

    override fun onCancel(arguments: Any?) {
        scanSink = null
        adapter?.cancelDiscovery()
        activity.unregisterQuietly(scanReceiver)
    }

    private fun emitScan() {
        scanSink?.success(found.values.map { it.toMap() })
    }

    private fun BluetoothDevice.toMap() = mapOf(
        "address" to address,
        "name" to (name ?: address),
        // A host that found the phone itself may say it is something else;
        // it connected as a host, so treat it as a computer then.
        "kind" to (hostKind() ?: "computer"),
        "paired" to (bondState == BluetoothDevice.BOND_BONDED),
    )

    fun dispose() {
        onCancel(null)
        if (pairingReceiverRegistered) activity.unregisterQuietly(pairingReceiver)
        hid?.let {
            it.unregisterApp()
            adapter?.closeProfileProxy(BluetoothProfile.HID_DEVICE, it)
        }
        executor.shutdown()
    }

    // --------------------------------------------------------------- helpers

    /// Laptops and desktops, and TVs, set-top boxes and displays.
    private fun BluetoothDevice.isHost() = hostKind() != null

    /**
     * What a device says it is, from its Bluetooth class: "computer", "phone"
     * or "tv", or null for anything else. Only these kinds are offered, so
     * earbuds, speakers, car kits and watches stay out of the list.
     */
    private fun BluetoothDevice.hostKind(): String? =
        when (bluetoothClass?.deviceClass) {
            BluetoothClass.Device.COMPUTER_LAPTOP,
            BluetoothClass.Device.COMPUTER_DESKTOP,
            BluetoothClass.Device.COMPUTER_SERVER,
            -> "computer"
            BluetoothClass.Device.PHONE_SMART,
            BluetoothClass.Device.PHONE_CELLULAR,
            -> "phone"
            BluetoothClass.Device.AUDIO_VIDEO_VIDEO_DISPLAY_AND_LOUDSPEAKER,
            BluetoothClass.Device.AUDIO_VIDEO_VIDEO_MONITOR,
            BluetoothClass.Device.AUDIO_VIDEO_SET_TOP_BOX,
            -> "tv"
            // Some Google TV and Android TV boxes report a wrong audio class
            // (car audio, for one). One that sends audio is a player, not
            // earbuds, a speaker or a car kit, which only receive it.
            else -> if (isAudioVideo() && sendsAudio()) "tv" else null
        }

    private fun BluetoothDevice.isAudioVideo() =
        bluetoothClass?.majorDeviceClass == BluetoothClass.Device.Major.AUDIO_VIDEO

    /** Whether the device's known services include A2DP Source (0x110A). */
    private fun BluetoothDevice.sendsAudio() =
        uuids?.any { it.uuid == A2DP_SOURCE } == true

    private fun Intent.device(): BluetoothDevice? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION")
            getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }

    private fun Context.registerSystemReceiver(receiver: BroadcastReceiver, filter: IntentFilter) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
    }

    private fun Context.unregisterQuietly(receiver: BroadcastReceiver) {
        try {
            unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
            // Not registered.
        }
    }
}
