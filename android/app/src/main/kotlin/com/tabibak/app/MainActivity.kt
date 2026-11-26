package com.tabibak.app

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var splashPending = false
    private var splashChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android 12+: remove the system splash right away (no fade), then tell
        // Flutter so the logo grow starts only when the splash is really gone.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashPending = true
            splashScreen.setOnExitAnimationListener { splashScreenView ->
                splashScreenView.remove()
                splashPending = false
                splashChannel?.invokeMethod("splashGone", null)
            }
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "tabibak/splash"
        )
        channel.setMethodCallHandler { call, result ->
            if (call.method == "splashPending") {
                result.success(splashPending)
            } else {
                result.notImplemented()
            }
        }
        splashChannel = channel
    }
}
