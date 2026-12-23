package com.dijlah.alseraj

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity: AudioServiceActivity() {
    private val CHANNEL = "com.dijlah.alseraj/timezone"
    private val HAPTICS_CHANNEL = "com.dijlah.alseraj/haptics"
    private val HOME_WIDGET_CHANNEL = "com.dijlah.alseraj/home_widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getTimeZone") {
                result.success(TimeZone.getDefault().id)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HAPTICS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "tick" -> {
                    vibratePattern(longArrayOf(0, 18), intArrayOf(0, 90))
                    result.success(true)
                }
                "separator" -> {
                    vibratePattern(longArrayOf(0, 75, 85, 95), intArrayOf(0, 255, 0, 255))
                    result.success(true)
                }
                "complete" -> {
                    vibratePattern(longArrayOf(0, 80, 80, 80, 80, 140), intArrayOf(0, 255, 0, 255, 0, 255))
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HOME_WIDGET_CHANNEL).setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<*, *>
            when (call.method) {
                "updatePrayerWidget" -> {
                    if (args != null) {
                        val prefs = getSharedPreferences(
                            PrayerTimesWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putString("cityName", args["cityName"] as? String ?: "")
                            .putString("hijriDate", args["hijriDate"] as? String ?: "")
                            .putString("nextPrayerName", args["nextPrayerName"] as? String ?: "")
                            .putString("nextPrayerTime", args["nextPrayerTime"] as? String ?: "--:--")
                            .putLong("nextPrayerMillis", (args["nextPrayerMillis"] as? Number)?.toLong() ?: 0L)
                            .putString("fajr", args["fajr"] as? String ?: "--:--")
                            .putString("dhuhr", args["dhuhr"] as? String ?: "--:--")
                            .putString("asr", args["asr"] as? String ?: "--:--")
                            .putString("maghrib", args["maghrib"] as? String ?: "--:--")
                            .putString("isha", args["isha"] as? String ?: "--:--")
                            .apply()
                        PrayerTimesWidgetProvider.updateAllWidgets(this)
                    }
                    result.success(true)
                }
                "updateChellehWidget" -> {
                    if (args != null) {
                        val prefs = getSharedPreferences(
                            ChellehWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putString("title", args["title"] as? String ?: "أربعينية الصلوات")
                            .putInt("activeDay", (args["activeDay"] as? Number)?.toInt() ?: 1)
                            .putInt("totalDays", (args["totalDays"] as? Number)?.toInt() ?: 40)
                            .putInt("completedDaysCount", (args["completedDaysCount"] as? Number)?.toInt() ?: 0)
                            .putInt("currentDayCount", (args["currentDayCount"] as? Number)?.toInt() ?: 0)
                            .putInt("targetCountPerDay", (args["targetCountPerDay"] as? Number)?.toInt() ?: 100)
                            .putBoolean("isTodayCompleted", args["isTodayCompleted"] as? Boolean ?: false)
                            .putInt("progressPercent", (args["progressPercent"] as? Number)?.toInt() ?: 0)
                            .apply()
                        ChellehWidgetProvider.updateAllWidgets(this)
                    }
                    result.success(true)
                }
                "updateNotesWidget" -> {
                    if (args != null) {
                        val prefs = getSharedPreferences(
                            NotesWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putInt("totalCount", (args["totalCount"] as? Number)?.toInt() ?: 0)
                            .putInt("activeRemindersCount", (args["activeRemindersCount"] as? Number)?.toInt() ?: 0)
                            .putString("previewTitle", args["previewTitle"] as? String ?: "")
                            .putString("previewContent", args["previewContent"] as? String ?: "")
                            .putString("previewReminder", args["previewReminder"] as? String ?: "")
                            .apply()
                        NotesWidgetProvider.updateAllWidgets(this)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun vibratePattern(timings: LongArray, amplitudes: IntArray) {
        val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

        if (vibrator == null || !vibrator.hasVibrator()) return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = VibrationEffect.createWaveform(timings, amplitudes, -1)
            val attrs = AudioAttributes.Builder()
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .setUsage(AudioAttributes.USAGE_ALARM)
                .build()
            @Suppress("DEPRECATION")
            vibrator.vibrate(effect, attrs)
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(timings, -1)
        }
    }
}
