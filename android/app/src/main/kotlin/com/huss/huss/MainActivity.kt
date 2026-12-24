package com.huss.huss

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ContentResolver
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var film: FilmBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        WidgetBridge.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        UpdaterBridge.register(this, flutterEngine.dartExecutor.binaryMessenger)
        film = FilmBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        // A film is watched without touching the phone, so it must not dim.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "huss/screen")
            .setMethodCallHandler { call, result ->
                if (call.method == "keepOn") {
                    val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                    if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (film?.onResult(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Draw under the notch in landscape too (belt and braces with the theme).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val attrs = window.attributes
            attrs.layoutInDisplayCutoutMode =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
                    android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
                else
                    android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            window.attributes = attrs
        }
        createHussChannel()
    }

    // The HUSS ALERTS channel carries the HUSS HUSS HUSS sound. On Android 8+
    // the sound belongs to the channel, so it must exist before a push arrives.
    // Bump the id suffix (v1 -> v2) when the sound changes: a channel's sound
    // cannot be edited after creation.
    private fun createHussChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val sound = Uri.parse(
            "${ContentResolver.SCHEME_ANDROID_RESOURCE}://$packageName/raw/huss_notification"
        )
        val channel = NotificationChannel(
            "huss_alerts_v1", "HUSS ALERTS", NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Someone HUSSed you"
            enableVibration(true)
            setSound(
                sound,
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)

        // Same alert with no sound or vibration: used when the person muted
        // HUSS or quiet hours apply, so the HUSS still arrives, silently.
        manager.createNotificationChannel(
            NotificationChannel("huss_silent_v1", "HUSS (silent)", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "HUSSes while sound is off or during quiet hours"
                setSound(null, null)
                enableVibration(false)
            }
        )
        // Connection requests and acceptances: normal system sound.
        manager.createNotificationChannel(
            NotificationChannel("huss_social_v1", "Connections", NotificationManager.IMPORTANCE_DEFAULT).apply {
                description = "Connection requests and acceptances"
            }
        )
    }
}
