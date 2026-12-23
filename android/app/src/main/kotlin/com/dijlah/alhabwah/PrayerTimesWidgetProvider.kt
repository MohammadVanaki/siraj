package com.dijlah.alseraj

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

class PrayerTimesWidgetProvider : AppWidgetProvider() {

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
        const val PREFS_NAME = "alseraj_prayer_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, PrayerTimesWidgetProvider::class.java)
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
            val cityName = prefs.getString("cityName", "السراج • أوقات الصلاة") ?: "السراج • أوقات الصلاة"
            val hijriDate = prefs.getString("hijriDate", "") ?: ""
            val nextPrayerName = prefs.getString("nextPrayerName", "الصلاة القادمة") ?: "الصلاة القادمة"
            val nextPrayerTime = prefs.getString("nextPrayerTime", "--:--") ?: "--:--"
            val nextPrayerMillis = prefs.getLong("nextPrayerMillis", 0L)
            val fajr = prefs.getString("fajr", "--:--") ?: "--:--"
            val dhuhr = prefs.getString("dhuhr", "--:--") ?: "--:--"
            val asr = prefs.getString("asr", "--:--") ?: "--:--"
            val maghrib = prefs.getString("maghrib", "--:--") ?: "--:--"
            val isha = prefs.getString("isha", "--:--") ?: "--:--"

            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)

            views.setTextViewText(R.id.widget_city, cityName)
            views.setTextViewText(
                R.id.widget_hijri_date,
                if (hijriDate.isNotEmpty()) hijriDate else "السراج"
            )
            views.setTextViewText(
                R.id.widget_next_prayer_label,
                "$nextPrayerName • $nextPrayerTime"
            )

            views.setTextViewText(R.id.widget_fajr_time, fajr)
            views.setTextViewText(R.id.widget_dhuhr_time, dhuhr)
            views.setTextViewText(R.id.widget_asr_time, asr)
            views.setTextViewText(R.id.widget_maghrib_time, maghrib)
            views.setTextViewText(R.id.widget_isha_time, isha)

            val remaining = nextPrayerMillis - System.currentTimeMillis()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && remaining > 0L) {
                val base = SystemClock.elapsedRealtime() + remaining
                views.setViewVisibility(R.id.widget_countdown, View.VISIBLE)
                views.setChronometerCountDown(R.id.widget_countdown, true)
                views.setChronometer(R.id.widget_countdown, base, null, true)
            } else {
                views.setViewVisibility(R.id.widget_countdown, View.GONE)
            }

            // Open app when user taps the widget
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                pendingFlags
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
