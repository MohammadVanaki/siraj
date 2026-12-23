package com.dijlah.alseraj

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.RemoteViews

class ChellehWidgetProvider : AppWidgetProvider() {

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
        const val PREFS_NAME = "alseraj_chelleh_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, ChellehWidgetProvider::class.java)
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
            val title = prefs.getString("title", "أربعينية الصلوات") ?: "أربعينية الصلوات"
            val activeDay = prefs.getInt("activeDay", 1)
            val totalDays = prefs.getInt("totalDays", 40)
            val completedDaysCount = prefs.getInt("completedDaysCount", 0)
            val currentDayCount = prefs.getInt("currentDayCount", 0)
            val targetCountPerDay = prefs.getInt("targetCountPerDay", 100)
            val isTodayCompleted = prefs.getBoolean("isTodayCompleted", false)
            val progressPercent = prefs.getInt("progressPercent", 0)

            val views = RemoteViews(context.packageName, R.layout.chelleh_widget)
            views.setTextViewText(R.id.chelleh_widget_title, title)
            views.setTextViewText(R.id.chelleh_widget_day_badge, "اليوم $activeDay / $totalDays")
            views.setProgressBar(R.id.chelleh_widget_progress, 100, progressPercent.coerceIn(0, 100), false)
            views.setTextViewText(R.id.chelleh_widget_percent, "$progressPercent%")

            val todayText = if (isTodayCompleted) {
                "تم إكمال ورد اليوم ✓"
            } else {
                "ورد اليوم: $currentDayCount / $targetCountPerDay"
            }
            views.setTextViewText(R.id.chelleh_widget_today_status, todayText)
            views.setTextViewText(R.id.chelleh_widget_completed_days, "المكتمل: $completedDaysCount")

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(context, 1, launchIntent, pendingFlags)
            views.setOnClickPendingIntent(R.id.chelleh_widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
