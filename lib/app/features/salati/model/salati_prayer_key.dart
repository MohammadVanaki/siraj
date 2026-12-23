import 'package:flutter/material.dart';

/// The five obligatory daily prayers in Twelver Shia (Imamiyyah) jurisprudence.
enum SalatiPrayerKey { fajr, dhuhr, asr, maghrib, isha }

extension SalatiPrayerKeyX on SalatiPrayerKey {
  String get key => name;

  String get arabicName {
    switch (this) {
      case SalatiPrayerKey.fajr:
        return 'صلاة الفجر';
      case SalatiPrayerKey.dhuhr:
        return 'صلاة الظهر';
      case SalatiPrayerKey.asr:
        return 'صلاة العصر';
      case SalatiPrayerKey.maghrib:
        return 'صلاة المغرب';
      case SalatiPrayerKey.isha:
        return 'صلاة العشاء';
    }
  }

  String get shortName {
    switch (this) {
      case SalatiPrayerKey.fajr:
        return 'الفجر';
      case SalatiPrayerKey.dhuhr:
        return 'الظهر';
      case SalatiPrayerKey.asr:
        return 'العصر';
      case SalatiPrayerKey.maghrib:
        return 'المغرب';
      case SalatiPrayerKey.isha:
        return 'العشاء';
    }
  }

  int get rakahCount {
    switch (this) {
      case SalatiPrayerKey.fajr:
        return 2;
      case SalatiPrayerKey.dhuhr:
      case SalatiPrayerKey.asr:
      case SalatiPrayerKey.isha:
        return 4;
      case SalatiPrayerKey.maghrib:
        return 3;
    }
  }

  IconData get icon {
    switch (this) {
      case SalatiPrayerKey.fajr:
        return Icons.wb_twilight_rounded;
      case SalatiPrayerKey.dhuhr:
        return Icons.wb_sunny_rounded;
      case SalatiPrayerKey.asr:
        return Icons.sunny_snowing;
      case SalatiPrayerKey.maghrib:
        return Icons.nights_stay_outlined;
      case SalatiPrayerKey.isha:
        return Icons.bedtime_rounded;
    }
  }

  static SalatiPrayerKey fromKey(String key) {
    return SalatiPrayerKey.values.firstWhere(
      (e) => e.name == key,
      orElse: () => SalatiPrayerKey.fajr,
    );
  }
}

/// Status of an obligatory daily prayer.
enum DailyPrayerStatus {
  /// لم يحن وقتها بعد
  notDue,

  /// حان وقتها
  due,

  /// تم أداؤها
  prayed,

  /// لم يُؤكّد أداؤها بعد
  unconfirmed,
}

extension DailyPrayerStatusX on DailyPrayerStatus {
  String get key => name;

  String get arabicLabel {
    switch (this) {
      case DailyPrayerStatus.notDue:
        return 'لم يحن وقتها بعد';
      case DailyPrayerStatus.due:
        return 'حان وقتها';
      case DailyPrayerStatus.prayed:
        return 'تم أداؤها';
      case DailyPrayerStatus.unconfirmed:
        return 'لم يُؤكّد أداؤها بعد';
    }
  }

  Color badgeColor(ColorScheme scheme) {
    switch (this) {
      case DailyPrayerStatus.notDue:
        return Colors.blueGrey;
      case DailyPrayerStatus.due:
        return Colors.amber.shade700;
      case DailyPrayerStatus.prayed:
        return Colors.green.shade600;
      case DailyPrayerStatus.unconfirmed:
        return Colors.deepOrange.shade600;
    }
  }

  static DailyPrayerStatus fromKey(String key) {
    return DailyPrayerStatus.values.firstWhere(
      (e) => e.name == key,
      orElse: () => DailyPrayerStatus.notDue,
    );
  }
}

/// Notification sound mode for an individual prayer.
enum PrayerSoundMode { adhan, beep, silent }

extension PrayerSoundModeX on PrayerSoundMode {
  String get key => name;

  String get arabicLabel {
    switch (this) {
      case PrayerSoundMode.adhan:
        return 'أذان';
      case PrayerSoundMode.beep:
        return 'تنبيه صوتي';
      case PrayerSoundMode.silent:
        return 'صامت';
    }
  }

  static PrayerSoundMode fromKey(String key) {
    return PrayerSoundMode.values.firstWhere(
      (e) => e.name == key,
      orElse: () => PrayerSoundMode.adhan,
    );
  }
}

/// Record stored in `daily_prayers` table.
class DailyPrayerRecord {
  final int? id;
  final String userId;
  final String prayerDate; // yyyy-MM-dd
  final SalatiPrayerKey prayerKey;
  final DailyPrayerStatus status;
  final String? prayedAt;
  final String updatedAt;
  final int syncStatus; // 0 = pending, 1 = synced

  const DailyPrayerRecord({
    this.id,
    required this.userId,
    required this.prayerDate,
    required this.prayerKey,
    required this.status,
    this.prayedAt,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  factory DailyPrayerRecord.fromMap(Map<String, dynamic> map) {
    return DailyPrayerRecord(
      id: map['id'] as int?,
      userId: map['user_id'] as String? ?? 'local_guest',
      prayerDate: map['prayer_date'] as String? ?? '',
      prayerKey: SalatiPrayerKeyX.fromKey(map['prayer_key'] as String? ?? 'fajr'),
      status: DailyPrayerStatusX.fromKey(map['status'] as String? ?? 'notDue'),
      prayedAt: map['prayed_at'] as String?,
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      syncStatus: map['sync_status'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'prayer_date': prayerDate,
      'prayer_key': prayerKey.key,
      'status': status.key,
      'prayed_at': prayedAt,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }
}
