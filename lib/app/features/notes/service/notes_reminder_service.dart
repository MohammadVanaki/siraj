import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:mawsueat/app/features/prayer_times/service/prayer_notification_service.dart';
import '../model/note_model.dart';

class NotesReminderService {
  static const String channelId = 'notes_reminder_channel';
  static const String channelName = 'تذكيرات ملاحظاتي';
  static const String channelDesc = 'تنبيهات الملاحظات والتذكيرات الشخصية';

  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static Future<void> _ensureInitializedAndPermissions() async {
    if (!_isSupportedPlatform) return;

    try {
      tz_data.initializeTimeZones();
    } catch (_) {}

    try {
      if (Get.isRegistered<PrayerNotificationService>()) {
        await PrayerNotificationService.to.requestNotificationPermissions();
      } else {
        const androidSettings = AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        );
        const darwinSettings = DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        await _notificationsPlugin.initialize(
          const InitializationSettings(
            android: androidSettings,
            iOS: darwinSettings,
          ),
        );
      }

      if (Platform.isAndroid) {
        final androidPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.requestNotificationsPermission();
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              channelName,
              description: channelDesc,
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('NotesReminderService channel/permission error: $e');
    }
  }

  static NotificationDetails _buildNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  static Future<bool> scheduleNoteReminder(NoteModel note) async {
    if (!_isSupportedPlatform) return false;

    await cancelNoteReminder(note.notificationId);

    if (!note.hasReminder || note.reminderAt == null || note.isCompleted) {
      return false;
    }

    try {
      await _ensureInitializedAndPermissions();

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime.from(note.reminderAt!, tz.local);

      if (note.repeat == NoteRepeat.none && scheduledDate.isBefore(now)) {
        return false;
      }

      if (note.repeat == NoteRepeat.daily) {
        while (scheduledDate.isBefore(now)) {
          scheduledDate = scheduledDate.add(const Duration(days: 1));
        }
      } else if (note.repeat == NoteRepeat.weekly) {
        while (scheduledDate.isBefore(now)) {
          scheduledDate = scheduledDate.add(const Duration(days: 7));
        }
      }

      final title = note.title.trim().isNotEmpty
          ? 'تذكير: ${note.title.trim()}'
          : 'تذكير من ملاحظاتي';
      final body = note.content.trim().isNotEmpty
          ? note.content.trim()
          : 'لديك تذكير مجدول الآن (${note.category.label})';

      DateTimeComponents? matchComponents;
      if (note.repeat == NoteRepeat.daily) {
        matchComponents = DateTimeComponents.time;
      } else if (note.repeat == NoteRepeat.weekly) {
        matchComponents = DateTimeComponents.dayOfWeekAndTime;
      }

      AndroidScheduleMode scheduleMode =
          AndroidScheduleMode.exactAllowWhileIdle;
      if (Platform.isAndroid) {
        final androidPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        final canExact =
            await androidPlugin?.canScheduleExactNotifications() ?? false;
        if (!canExact) {
          scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
        }
      }

      try {
        await _notificationsPlugin.zonedSchedule(
          note.notificationId,
          title,
          body,
          scheduledDate,
          _buildNotificationDetails(),
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: scheduleMode,
          matchDateTimeComponents: matchComponents,
          payload: 'notes:${note.id ?? ''}',
        );
      } catch (e) {
        // Fallback to inexact if exact alarm permission was denied at runtime
        if (Platform.isAndroid &&
            scheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
          await _notificationsPlugin.zonedSchedule(
            note.notificationId,
            title,
            body,
            scheduledDate,
            _buildNotificationDetails(),
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: matchComponents,
            payload: 'notes:${note.id ?? ''}',
          );
        } else {
          rethrow;
        }
      }

      debugPrint(
        'Scheduled note reminder #${note.notificationId} for $scheduledDate (${note.repeat.key})',
      );
      return true;
    } catch (e) {
      debugPrint('Error scheduling note reminder: $e');
      return false;
    }
  }

  /// Sends an immediate test notification to verify permissions & sound
  static Future<void> showTestNotification() async {
    if (!_isSupportedPlatform) return;
    try {
      await _ensureInitializedAndPermissions();
      await _notificationsPlugin.show(
        999991,
        'تجربة تنبيه ملاحظاتي',
        'الإشعارات تعمل بشكل صحيح في تطبيق السراج',
        _buildNotificationDetails(),
        payload: 'notes:test',
      );
    } catch (e) {
      debugPrint('Error showing test notification: $e');
    }
  }

  static Future<void> cancelNoteReminder(int notificationId) async {
    if (!_isSupportedPlatform) return;
    try {
      await _notificationsPlugin.cancel(notificationId);
    } catch (e) {
      debugPrint('Error cancelling note reminder: $e');
    }
  }
}
