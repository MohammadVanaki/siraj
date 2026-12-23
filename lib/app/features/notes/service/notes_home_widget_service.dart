import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../model/note_model.dart';
import '../view/widgets/note_formatters.dart';

class NotesHomeWidgetService {
  static const MethodChannel _channel = MethodChannel(
    'com.dijlah.alseraj/home_widget',
  );

  static Future<void> updateWidget(List<NoteModel> notes) async {
    if (kIsWeb || !Platform.isAndroid) return;

    final totalCount = notes.length;
    final activeRemindersCount = notes.where((n) => n.isReminderActive).length;

    NoteModel? featured;
    for (final n in notes) {
      if (!n.isCompleted && n.isReminderActive) {
        featured = n;
        break;
      }
    }
    featured ??= notes.cast<NoteModel?>().firstWhere(
      (n) => n != null && !n.isCompleted,
      orElse: () => notes.isNotEmpty ? notes.first : null,
    );

    final previewTitle = featured != null
        ? (featured.title.trim().isNotEmpty
              ? featured.title.trim()
              : featured.category.label)
        : 'لا توجد ملاحظات بعد';
    final previewContent = featured != null
        ? (featured.content.trim().isNotEmpty
              ? featured.content.trim()
              : 'ملاحظة بدون نص')
        : 'افتح السراج لإضافة ملاحظة أو تذكير جديد';
    final previewReminder =
        (featured != null &&
            featured.hasReminder &&
            featured.reminderAt != null &&
            !featured.isCompleted)
        ? formatArabicReminderDateTime(featured.reminderAt!)
        : '';

    try {
      await _channel.invokeMethod('updateNotesWidget', {
        'totalCount': totalCount,
        'activeRemindersCount': activeRemindersCount,
        'previewTitle': previewTitle,
        'previewContent': previewContent,
        'previewReminder': previewReminder,
      });
    } catch (e) {
      debugPrint('NotesHomeWidgetService update error: $e');
    }
  }
}
