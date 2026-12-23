package com.dijlah.alseraj

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.view.View
import android.widget.RemoteViews

class NotesWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "alseraj_notes_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, NotesWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val totalCount = prefs.getInt("totalCount", 0)
            val activeRemindersCount = prefs.getInt("activeRemindersCount", 0)
            val previewTitle = prefs.getString("previewTitle", "لا توجد ملاحظات بعد") ?: "لا توجد ملاحظات بعد"
            val previewContent = prefs.getString("previewContent", "افتح السراج لإضافة ملاحظة أو تذكير جديد") ?: "افتح السراج لإضافة ملاحظة أو تذكير جديد"
            val previewReminder = prefs.getString("previewReminder", "") ?: ""

            val views = RemoteViews(context.packageName, R.layout.notes_widget)
            val statsText = if (activeRemindersCount > 0) {
                "$totalCount ملاحظة • $activeRemindersCount تذكير"
            } else {
                "$totalCount ملاحظة"
            }
            views.setTextViewText(R.id.notes_widget_stats, statsText)
            views.setTextViewText(R.id.notes_widget_preview_title, previewTitle)
            views.setTextViewText(R.id.notes_widget_preview_content, previewContent)

            if (previewReminder.isNotEmpty()) {
                views.setViewVisibility(R.id.notes_widget_preview_reminder, View.VISIBLE)
                views.setTextViewText(R.id.notes_widget_preview_reminder, previewReminder)
            } else {
                views.setViewVisibility(R.id.notes_widget_preview_reminder, View.GONE)
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(context, 2, launchIntent, pendingFlags)
            views.setOnClickPendingIntent(R.id.notes_widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
