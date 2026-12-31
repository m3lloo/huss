package com.huss.huss

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugins.GeneratedPluginRegistrant

/// Runs when the widget's HUSS button is tapped. Starts a headless Flutter
/// engine whose entry point (widgetMain in Dart) sends the HUSS and reports back.
class HussWidgetSendReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION) return
        val app = context.applicationContext
        val pending = goAsync()
        val handler = Handler(Looper.getMainLooper())

        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)

        val engine = FlutterEngine(app)
        GeneratedPluginRegistrant.registerWith(engine)

        var finished = false
        fun finish() {
            if (finished) return
            finished = true
            engine.destroy()
            pending.finish()
        }
        WidgetBridge.register(app, engine.dartExecutor.binaryMessenger) { handler.post { finish() } }
        // A broadcast may only run for about ten seconds, so never hold it longer.
        handler.postDelayed({
            // Cut off half way: nobody knows whether it went out.
            if (!finished) WidgetBridge.setStatus(app, "Open HUSS to check")
            finish()
        }, 9000)

        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "widgetMain")
        )
    }

    companion object {
        const val ACTION = "com.huss.huss.WIDGET_SEND"
    }
}
