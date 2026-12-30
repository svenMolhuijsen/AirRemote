package dev.airremote.app

import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var hid: HidController? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        hid = HidController(this, flutterEngine.dartExecutor.binaryMessenger)
        CrispHaptics(this).attach(flutterEngine, flutterEngine.dartExecutor.binaryMessenger)
        NetworkChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == HidController.PERMISSION_REQUEST) {
            hid?.onPermissionsResult(
                grantResults.isNotEmpty() &&
                    grantResults.all { it == PackageManager.PERMISSION_GRANTED },
            )
        }
    }

    @Deprecated("Still the way to hear back from ACTION_REQUEST_DISCOVERABLE")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == HidController.VISIBLE_REQUEST) hid?.onVisibleResult(resultCode)
    }

    override fun onDestroy() {
        hid?.dispose()
        hid = null
        super.onDestroy()
    }
}
