import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../model/prayer_time_item.dart';
import '../model/prayer_type.dart';

class PrayerHomeWidgetService {
  static const MethodChannel _channel = MethodChannel(
    'com.dijlah.alseraj/home_widget',
  );

  static Future<void> updateWidget({
    required String cityName,
    required String hijriDate,
    required List<PrayerTimeItem> todayPrayers,
    required PrayerTimeItem? nextPrayer,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    String timeFor(PrayerType type) {
      for (final item in todayPrayers) {
        if (item.type == type) return item.formattedTime;
      }
      return '--:--';
    }

    try {
      await _channel.invokeMethod('updatePrayerWidget', {
        'cityName': cityName,
        'hijriDate': hijriDate,
        'nextPrayerName': nextPrayer?.arabicName ?? 'الصلاة القادمة',
        'nextPrayerTime': nextPrayer?.formattedTime ?? '--:--',
        'nextPrayerMillis': nextPrayer?.dateTime.millisecondsSinceEpoch ?? 0,
        'fajr': timeFor(PrayerType.fajr),
        'dhuhr': timeFor(PrayerType.dhuhr),
        'asr': timeFor(PrayerType.asr),
        'maghrib': timeFor(PrayerType.maghrib),
        'isha': timeFor(PrayerType.isha),
      });
    } catch (e) {
      debugPrint('PrayerHomeWidgetService update error: $e');
    }
  }
}
