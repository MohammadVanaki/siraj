import 'dart:convert';
import 'salati_prayer_key.dart';

/// Represents `qadha_balances` table row.
class QadhaBalance {
  final int? id;
  final String userId;
  final SalatiPrayerKey prayerKey;
  final int initialCount;
  final int completedCount;
  final int remainingCount;
  final String updatedAt;
  final int syncStatus;

  const QadhaBalance({
    this.id,
    required this.userId,
    required this.prayerKey,
    required this.initialCount,
    required this.completedCount,
    required this.remainingCount,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  double get progress {
    if (initialCount <= 0) return completedCount > 0 ? 1.0 : 0.0;
    return (completedCount / initialCount).clamp(0.0, 1.0);
  }

  QadhaBalance copyWith({
    int? id,
    String? userId,
    SalatiPrayerKey? prayerKey,
    int? initialCount,
    int? completedCount,
    int? remainingCount,
    String? updatedAt,
    int? syncStatus,
  }) {
    return QadhaBalance(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prayerKey: prayerKey ?? this.prayerKey,
      initialCount: initialCount ?? this.initialCount,
      completedCount: completedCount ?? this.completedCount,
      remainingCount: remainingCount ?? this.remainingCount,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  factory QadhaBalance.fromMap(Map<String, dynamic> map) {
    return QadhaBalance(
      id: map['id'] as int?,
      userId: map['user_id'] as String? ?? 'local_guest',
      prayerKey: SalatiPrayerKeyX.fromKey(map['prayer_key'] as String? ?? 'fajr'),
      initialCount: (map['initial_count'] as num?)?.toInt() ?? 0,
      completedCount: (map['completed_count'] as num?)?.toInt() ?? 0,
      remainingCount: (map['remaining_count'] as num?)?.toInt() ?? 0,
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'prayer_key': prayerKey.key,
      'initial_count': initialCount,
      'completed_count': completedCount,
      'remaining_count': remainingCount,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}

/// Represents `qadha_records` table row with audit trail support.
class QadhaRecord {
  final int? id;
  final String clientOpId;
  final String userId;
  final SalatiPrayerKey prayerKey;
  final int count; // positive for logged qadha, negative for correction delta
  final String recordDate; // yyyy-MM-dd
  final String? note;
  final bool isCorrection;
  final int? parentRecordId;
  final String createdAt;
  final String updatedAt;
  final int syncStatus;

  const QadhaRecord({
    this.id,
    required this.clientOpId,
    required this.userId,
    required this.prayerKey,
    required this.count,
    required this.recordDate,
    this.note,
    this.isCorrection = false,
    this.parentRecordId,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  factory QadhaRecord.fromMap(Map<String, dynamic> map) {
    return QadhaRecord(
      id: map['id'] as int?,
      clientOpId: map['client_op_id'] as String? ?? '',
      userId: map['user_id'] as String? ?? 'local_guest',
      prayerKey: SalatiPrayerKeyX.fromKey(map['prayer_key'] as String? ?? 'fajr'),
      count: (map['count'] as num?)?.toInt() ?? 0,
      recordDate: map['record_date'] as String? ?? '',
      note: map['note'] as String?,
      isCorrection: (map['is_correction'] as num?)?.toInt() == 1 || map['is_correction'] == true,
      parentRecordId: (map['parent_record_id'] as num?)?.toInt(),
      createdAt: map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'client_op_id': clientOpId,
      'user_id': userId,
      'prayer_key': prayerKey.key,
      'count': count,
      'record_date': recordDate,
      'note': note,
      'is_correction': isCorrection ? 1 : 0,
      'parent_record_id': parentRecordId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}

/// Represents `qadha_plans` table row.
class QadhaPlan {
  final int? id;
  final String userId;
  final int dailyTarget; // e.g. 1, 5, 10, or sum of perPrayerTargets
  final Map<SalatiPrayerKey, int> perPrayerTargets;
  final List<int> activeWeekdays; // 1=Mon .. 7=Sun (DateTime.weekday)
  final int weeklyTarget;
  final int monthlyTarget;
  final bool isActive;
  final String updatedAt;
  final int syncStatus;

  const QadhaPlan({
    this.id,
    required this.userId,
    this.dailyTarget = 5,
    this.perPrayerTargets = const {
      SalatiPrayerKey.fajr: 1,
      SalatiPrayerKey.dhuhr: 1,
      SalatiPrayerKey.asr: 1,
      SalatiPrayerKey.maghrib: 1,
      SalatiPrayerKey.isha: 1,
    },
    this.activeWeekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.weeklyTarget = 35,
    this.monthlyTarget = 150,
    this.isActive = true,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  QadhaPlan copyWith({
    int? id,
    String? userId,
    int? dailyTarget,
    Map<SalatiPrayerKey, int>? perPrayerTargets,
    List<int>? activeWeekdays,
    int? weeklyTarget,
    int? monthlyTarget,
    bool? isActive,
    String? updatedAt,
    int? syncStatus,
  }) {
    return QadhaPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      perPrayerTargets: perPrayerTargets ?? this.perPrayerTargets,
      activeWeekdays: activeWeekdays ?? this.activeWeekdays,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  factory QadhaPlan.fromMap(Map<String, dynamic> map) {
    final rawPerPrayer = map['per_prayer_targets_json'];
    final Map<SalatiPrayerKey, int> parsedPerPrayer = {};
    if (rawPerPrayer is String && rawPerPrayer.isNotEmpty) {
      final decoded = jsonDecode(rawPerPrayer) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        parsedPerPrayer[SalatiPrayerKeyX.fromKey(entry.key)] =
            (entry.value as num?)?.toInt() ?? 0;
      }
    }

    final rawWeekdays = map['active_weekdays_json'];
    List<int> parsedWeekdays = [1, 2, 3, 4, 5, 6, 7];
    if (rawWeekdays is String && rawWeekdays.isNotEmpty) {
      parsedWeekdays = (jsonDecode(rawWeekdays) as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList();
    }

    return QadhaPlan(
      id: map['id'] as int?,
      userId: map['user_id'] as String? ?? 'local_guest',
      dailyTarget: (map['daily_target'] as num?)?.toInt() ?? 5,
      perPrayerTargets: parsedPerPrayer.isEmpty
          ? const {
              SalatiPrayerKey.fajr: 1,
              SalatiPrayerKey.dhuhr: 1,
              SalatiPrayerKey.asr: 1,
              SalatiPrayerKey.maghrib: 1,
              SalatiPrayerKey.isha: 1,
            }
          : parsedPerPrayer,
      activeWeekdays: parsedWeekdays,
      weeklyTarget: (map['weekly_target'] as num?)?.toInt() ?? 35,
      monthlyTarget: (map['monthly_target'] as num?)?.toInt() ?? 150,
      isActive: (map['is_active'] as num?)?.toInt() != 0,
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    final perPrayerMap = {
      for (final entry in perPrayerTargets.entries) entry.key.key: entry.value,
    };
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'daily_target': dailyTarget,
      'per_prayer_targets_json': jsonEncode(perPrayerMap),
      'active_weekdays_json': jsonEncode(activeWeekdays),
      'weekly_target': weeklyTarget,
      'monthly_target': monthlyTarget,
      'is_active': isActive ? 1 : 0,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}

/// Represents `prayer_notifications` table row.
class PrayerNotificationConfig {
  final int? id;
  final String userId;
  final SalatiPrayerKey prayerKey;
  final bool enabled;
  final int reminderAfterMinutes;
  final PrayerSoundMode soundMode;
  final String updatedAt;
  final int syncStatus;

  const PrayerNotificationConfig({
    this.id,
    required this.userId,
    required this.prayerKey,
    this.enabled = true,
    this.reminderAfterMinutes = 15,
    this.soundMode = PrayerSoundMode.adhan,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  PrayerNotificationConfig copyWith({
    int? id,
    String? userId,
    SalatiPrayerKey? prayerKey,
    bool? enabled,
    int? reminderAfterMinutes,
    PrayerSoundMode? soundMode,
    String? updatedAt,
    int? syncStatus,
  }) {
    return PrayerNotificationConfig(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prayerKey: prayerKey ?? this.prayerKey,
      enabled: enabled ?? this.enabled,
      reminderAfterMinutes: reminderAfterMinutes ?? this.reminderAfterMinutes,
      soundMode: soundMode ?? this.soundMode,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  factory PrayerNotificationConfig.fromMap(Map<String, dynamic> map) {
    return PrayerNotificationConfig(
      id: map['id'] as int?,
      userId: map['user_id'] as String? ?? 'local_guest',
      prayerKey: SalatiPrayerKeyX.fromKey(map['prayer_key'] as String? ?? 'fajr'),
      enabled: (map['enabled'] as num?)?.toInt() != 0,
      reminderAfterMinutes: (map['reminder_after_minutes'] as num?)?.toInt() ?? 15,
      soundMode: PrayerSoundModeX.fromKey(map['sound_mode'] as String? ?? 'adhan'),
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'prayer_key': prayerKey.key,
      'enabled': enabled ? 1 : 0,
      'reminder_after_minutes': reminderAfterMinutes,
      'sound_mode': soundMode.key,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}

/// Represents `prayer_settings` table row.
class SalatiSettings {
  final int? id;
  final String userId;
  final int marjaId;
  final bool hasCompletedQadhaSetup;
  final String updatedAt;
  final int syncStatus;

  const SalatiSettings({
    this.id,
    required this.userId,
    this.marjaId = 1,
    this.hasCompletedQadhaSetup = false,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  SalatiSettings copyWith({
    int? id,
    String? userId,
    int? marjaId,
    bool? hasCompletedQadhaSetup,
    String? updatedAt,
    int? syncStatus,
  }) {
    return SalatiSettings(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      marjaId: marjaId ?? this.marjaId,
      hasCompletedQadhaSetup: hasCompletedQadhaSetup ?? this.hasCompletedQadhaSetup,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  factory SalatiSettings.fromMap(Map<String, dynamic> map) {
    return SalatiSettings(
      id: map['id'] as int?,
      userId: map['user_id'] as String? ?? 'local_guest',
      marjaId: (map['marja_id'] as num?)?.toInt() ?? 1,
      hasCompletedQadhaSetup: (map['has_completed_qadha_setup'] as num?)?.toInt() == 1,
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'marja_id': marjaId,
      'has_completed_qadha_setup': hasCompletedQadhaSetup ? 1 : 0,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}
