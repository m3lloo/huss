package com.huss.huss

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/// The HUSS home-screen widget: the chosen person's name and a HUSS button.
/// Tapping the button starts HussWidgetSendReceiver, which runs the same Dart
/// send as the app (same Firestore rules). Before anyone is chosen it opens the app.
class HussWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        draw(context, manager, ids)
    }

    companion object {
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, HussWidgetProvider::class.java))
            if (ids.isNotEmpty()) draw(context, manager, ids)
        }

        private fun draw(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val p = WidgetBridge.prefs(context)
            val uid = p.getString("uid", "") ?: ""
            val name = p.getString("name", "") ?: ""
            val status = p.getString("status", "") ?: ""
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

            ids.forEach { id ->
                val views = RemoteViews(context.packageName, R.layout.huss_widget)
                if (uid.isEmpty()) {
                    views.setTextViewText(R.id.huss_widget_name, "HUSS")
                    views.setTextViewText(R.id.huss_widget_status, "Open HUSS and pick someone")
                    val open = Intent(context, MainActivity::class.java)
                    views.setOnClickPendingIntent(
                        R.id.huss_widget_button,
                        PendingIntent.getActivity(context, 0, open, flags),
                    )
                } else {
                    views.setTextViewText(R.id.huss_widget_name, name)
                    views.setTextViewText(R.id.huss_widget_status, status)
                    val send = Intent(context, HussWidgetSendReceiver::class.java)
                        .setAction(HussWidgetSendReceiver.ACTION)
                    views.setOnClickPendingIntent(
                        R.id.huss_widget_button,
                        PendingIntent.getBroadcast(context, 0, send, flags),
                    )
                }
                manager.updateAppWidget(id, views)
            }
        }
    }
}
