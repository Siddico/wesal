package com.wesal.app

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val mapsChannel = "com.wassal.app/maps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, mapsChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "openNativeMap") {
                    val lat = call.argument<Double>("lat")
                    val lng = call.argument<Double>("lng")
                    val label = call.argument<String>("label") ?: "المسجد"
                    if (lat == null || lng == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(openNativeMapApp(lat, lng, label))
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Launches a real native maps app by explicit package name so unrelated apps
     * (like Zoom) and web browsers can NEVER hijack the intent.
     */
    private fun openNativeMapApp(lat: Double, lng: Double, label: String): Boolean {
        val encodedLabel = Uri.encode(label)
        val targets = listOf(
            // 1. Google Maps app directly (pin + label)
            "com.google.android.apps.maps" to "geo:$lat,$lng?q=$lat,$lng($encodedLabel)",
            // 2. Google Maps turn-by-turn fallback
            "com.google.android.apps.maps" to "google.navigation:q=$lat,$lng",
            // 3. Huawei Petal Maps (for HMS devices without Google Maps)
            "com.huawei.maps.app" to "geo:$lat,$lng?q=$lat,$lng($encodedLabel)",
            // 4. Waze
            "com.waze" to "waze://?ll=$lat,$lng&navigate=yes",
        )

        for ((pkg, uriString) in targets) {
            try {
                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uriString)).apply {
                    setPackage(pkg)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                if (intent.resolveActivity(packageManager) != null) {
                    startActivity(intent)
                    return true
                }
            } catch (_: Exception) {
                // Try next target
            }
        }
        return false
    }
}
