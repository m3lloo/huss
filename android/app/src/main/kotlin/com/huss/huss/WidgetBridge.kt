package com.huss.huss

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/// Link between the home-screen widget and Dart. The app (and the headless
/// engine started by the widget's button) talk to it over one channel.
object WidgetBridge {
    const val CHANNEL = "huss/widget"
    private const val PREFS = "huss_widget"

    fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun setStatus(context: Context, text: String) {
        prefs(context).edit().putString("status", text).apply()
        HussWidgetProvider.refresh(context)
    }

    fun register(context: Context, messenger: BinaryMessenger, onDone: (() -> Unit)? = null) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            val p = prefs(context)
            when (call.method) {
                "setTarget" -> {
                    p.edit()
                        .putString("uid", call.argument<String>("uid") ?: "")
                        .putString("name", call.argument<String>("name") ?: "")
                        .putString("status", "")
                        .apply()
                    HussWidgetProvider.refresh(context)
                    result.success(null)
                }
                "getTarget" -> result.success(
                    mapOf("uid" to (p.getString("uid", "") ?: ""), "name" to (p.getString("name", "") ?: ""))
                )
                "setStatus" -> {
                    setStatus(context, call.argument<String>("text") ?: "")
                    result.success(null)
                }
                "done" -> {
                    onDone?.invoke()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
