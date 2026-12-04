package edu.dku.cs306.dku_amcs_os_simulator

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterShellArgs
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun getFlutterShellArgs(): FlutterShellArgs =
        super.getFlutterShellArgs().apply {
            // Emulator EGL can stall while inspecting Impeller shaders.
            if (Build.HARDWARE == "ranchu" || Build.HARDWARE == "goldfish") {
                remove(FlutterShellArgs.ARG_ENABLE_IMPELLER)
                add(FlutterShellArgs.ARG_DISABLE_IMPELLER)
            }
        }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/catalog")
            .setMethodCallHandler { call, result ->
                val uri = (call.arguments as? String)?.let(android.net.Uri::parse)
                if (call.method != "open" || uri?.scheme != "https" ||
                    uri.host !in setOf("ugstudies.dukekunshan.edu.cn", "dkuhub.dku.edu.cn")) {
                    result.notImplemented()
                } else {
                    try {
                        startActivity(android.content.Intent(android.content.Intent.ACTION_VIEW, uri))
                        result.success(null)
                    } catch (_: android.content.ActivityNotFoundException) {
                        result.error("no_browser", "Browser unavailable", null)
                    }
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "filesDirectory") {
                    result.success(filesDir.absolutePath)
                } else {
                    result.notImplemented()
                }
            }
    }
}
