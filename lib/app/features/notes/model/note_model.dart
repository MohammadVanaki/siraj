import 'package:flutter/material.dart';

enum NoteCategory {
  general('general', 'عام', Icons.note_alt_outlined),
  worship('worship', 'عبادات وأدعية', Icons.auto_awesome_outlined),
  ziyarat('ziyarat', 'زيارة ومناسبات', Icons.mosque_outlined),
  personal('personal', 'مهام شخصية', Icons.task_alt_rounded),
  reflections('reflections', 'خواطر وتأملات', Icons.lightbulb_outline_rounded);

  final String key;
  final String label;
  final IconData icon;

  const NoteCategory(this.key, this.label, this.icon);

  static NoteCategory fromKey(String? key) {
    return NoteCategory.values.firstWhere(
      (e) => e.key == key,
      orElse: () => NoteCategory.general,
    );
  }
}

enum NoteRepeat {
  none('none', 'مرة واحدة'),
  daily('daily', 'يومياً'),
  weekly('weekly', 'أسبوعياً');

  final String key;
  final String label;

  const NoteRepeat(this.key, this.label);

  static NoteRepeat fromKey(String? key) {
    return NoteRepeat.values.firstWhere(
      (e) => e.key == key,
      orElse: () => NoteRepeat.none,
    );
  }
}

class NoteModel {
  final int? id;
  final String title;
  final String content;
  final NoteCategory category;
  final int colorIndex;
  final bool isPinned;
  final bool isCompleted;
  final bool hasReminder;
  final DateTime? reminderAt;
  final NoteRepeat repeat;
  final int notificationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    this.id,
    required this.title,
    required this.content,
    this.category = NoteCategory.general,
    this.colorIndex = 0,
    this.isPinned = false,
    this.isCompleted = false,
    this.hasReminder = false,
    this.reminderAt,
    this.repeat = NoteRepeat.none,
    required this.notificationId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isReminderActive {
    if (!hasReminder || reminderAt == null || isCompleted) return false;
    if (repeat != NoteRepeat.none) return true;
    return reminderAt!.isAfter(DateTime.now());
  }

  bool get isReminderPast {
    if (!hasReminder || reminderAt == null || isCompleted) return false;
    if (repeat != NoteRepeat.none) return false;
    return reminderAt!.isBefore(DateTime.now());
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    NoteCategory? category,
    int? colorIndex,
    bool? isPinned,
    bool? isCompleted,
    bool? hasReminder,
    DateTime? reminderAt,
    bool clearReminderAt = false,
    NoteRepeat? repeat,
    int? notificationId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      colorIndex: colorIndex ?? this.colorIndex,
      isPinned: isPinned ?? this.isPinned,
      isCompleted: isCompleted ?? this.isCompleted,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderAt: clearReminderAt ? null : (reminderAt ?? this.reminderAt),
      repeat: repeat ?? this.repeat,
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'category': category.key,
      'color_index': colorIndex,
      'is_pinned': isPinned ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
      'has_reminder': hasReminder ? 1 : 0,
      'reminder_at': reminderAt?.toIso8601String(),
      'repeat_mode': repeat.key,
      'notification_id': notificationId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      category: NoteCategory.fromKey(map['category'] as String?),
      colorIndex: (map['color_index'] as int?) ?? 0,
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      hasReminder: (map['has_reminder'] as int? ?? 0) == 1,
      reminderAt: map['reminder_at'] != null
          ? DateTime.tryParse(map['reminder_at'] as String)
          : null,
      repeat: NoteRepeat.fromKey(map['repeat_mode'] as String?),
      notificationId: (map['notification_id'] as int?) ?? 100000,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse((map['updated_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
