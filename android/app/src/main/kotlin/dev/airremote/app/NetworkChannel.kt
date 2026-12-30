package dev.airremote.app

import android.content.Context
import android.net.wifi.WifiManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Holds a Wi-Fi multicast lock while Dart browses for Google TVs: without it
 * many Wi-Fi drivers drop the mDNS answers to save battery.
 */
class NetworkChannel(context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val lock: WifiManager.MulticastLock? =
        (context.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager?)
            ?.createMulticastLock("airremote-mdns")
            ?.apply { setReferenceCounted(true) }

    init {
        MethodChannel(messenger, "airremote/network").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "multicastLock") return result.notImplemented()
        val lock = lock ?: return result.success(null)
        if (call.arguments == true) {
            lock.acquire()
        } else if (lock.isHeld) {
            lock.release()
        }
        result.success(null)
    }
}
