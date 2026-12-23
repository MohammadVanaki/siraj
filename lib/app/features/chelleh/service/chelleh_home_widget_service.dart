import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../model/chelleh_model.dart';

class ChellehHomeWidgetService {
  static const MethodChannel _channel = MethodChannel(
    'com.dijlah.alseraj/home_widget',
  );

  static Future<void> updateWidget(ChellehModel model) async {
    if (kIsWeb || !Platform.isAndroid) return;

    final totalDays = model.totalDays > 0 ? model.totalDays : 40;
    try {
      await _channel.invokeMethod('updateChellehWidget', {
        'title': model.title,
        'activeDay': model.activeDayNumber,
        'totalDays': totalDays,
        'completedDaysCount': model.completedDays.length,
        'currentDayCount': model.currentDayCount,
        'targetCountPerDay': model.targetCountPerDay,
        'isTodayCompleted': model.isTodayCompleted,
        'progressPercent': (model.overallProgress * 100).round(),
      });
    } catch (e) {
      debugPrint('ChellehHomeWidgetService update error: $e');
    }
  }
}
