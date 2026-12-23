import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:mawsueat/app/features/prayer_times/controller/prayer_times_controller.dart';
import 'package:mawsueat/app/features/prayer_times/model/prayer_time_item.dart';
import 'package:mawsueat/app/features/prayer_times/model/prayer_type.dart';
import '../model/fiqh_ruling_item.dart';
import '../model/qadha_models.dart';
import '../model/salati_prayer_key.dart';
import '../service/salati_db.dart';
import '../service/salati_sync_service.dart';

class SalatiController extends GetxController {
  final GetStorage _storage = GetStorage();
  static const String _lastTabStorageKey = 'salati_last_tab_index';

  late final PrayerTimesController prayerTimesController;

  // Navigation & loading
  final RxInt currentTabIndex = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isSyncing = false.obs;

  // Core state
  final Rx<SalatiSettings> settings = SalatiSettings(
    userId: 'local_guest',
    updatedAt: DateTime.now().toIso8601String(),
  ).obs;

  final RxMap<SalatiPrayerKey, DailyPrayerStatus> todayStatuses =
      <SalatiPrayerKey, DailyPrayerStatus>{}.obs;
  final RxList<DailyPrayerRecord> monthDailyRecords = <DailyPrayerRecord>[].obs;

  final RxList<QadhaBalance> qadhaBalances = <QadhaBalance>[].obs;
  final RxList<QadhaRecord> qadhaRecords = <QadhaRecord>[].obs;
  final Rx<QadhaPlan> qadhaPlan = QadhaPlan(
    userId: 'local_guest',
    updatedAt: DateTime.now().toIso8601String(),
  ).obs;
  final RxList<PrayerNotificationConfig> notificationConfigs =
      <PrayerNotificationConfig>[].obs;

  // Calendar state
  final Rx<DateTime> focusedCalendarMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1).obs;

  // Adherence metrics
  final RxDouble weeklyAdherence = 0.0.obs;
  final RxDouble monthlyAdherence = 0.0.obs;

  String get userId => SalatiSyncService.activeUserId;
  String get todayDateStr => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void onInit() {
    super.onInit();
    prayerTimesController = Get.isRegistered<PrayerTimesController>()
        ? Get.find<PrayerTimesController>()
        : Get.put(PrayerTimesController());

    final savedTab = _storage.read<int>(_lastTabStorageKey) ?? 0;
    currentTabIndex.value = savedTab.clamp(0, 3);

    ever(prayerTimesController.todayPrayers, (_) => _recomputeTodayStatuses());
    loadAllData();
  }

  void setTabIndex(int index) {
    currentTabIndex.value = index;
    _storage.write(_lastTabStorageKey, index);
  }

  Future<void> loadAllData() async {
    isLoading.value = true;
    try {
      final uid = userId;
      settings.value = await SalatiDatabase.getOrCreateSettings(uid);
      qadhaBalances.value = await SalatiDatabase.getOrInitQadhaBalances(uid);
      qadhaRecords.value = await SalatiDatabase.getQadhaRecords(uid);
      qadhaPlan.value = await SalatiDatabase.getOrCreateQadhaPlan(uid);
      notificationConfigs.value = await SalatiDatabase.getOrInitNotifications(uid);

      await _loadMonthDailyPrayers(focusedCalendarMonth.value);
      await _recomputeTodayStatuses();
      await _recomputeAdherenceStats();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncNow({bool showFeedback = true}) async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final ok = await SalatiSyncService.syncAllPending();
      if (showFeedback) {
        final ctx = Get.context;
        if (ctx != null && ctx.mounted) {
          final messenger = ScaffoldMessenger.maybeOf(ctx);
          messenger?.hideCurrentSnackBar();
          messenger?.showSnackBar(
            SnackBar(
              content: Text(
                ok
                    ? 'تمت مزامنة بيانات صلاتي مع حسابك بنجاح'
                    : 'الوضع المحلي مفعل؛ سيتم المزامنة عند تسجيل الدخول وتوفر الإنترنت',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      isSyncing.value = false;
    }
  }

  // =========================================================================
  // 1. Daily Prayers (الصلوات اليومية)
  // =========================================================================

  PrayerTimeItem? getPrayerTimeItem(SalatiPrayerKey key) {
    final targetType = _toPrayerType(key);
    for (final item in prayerTimesController.todayPrayers) {
      if (item.type == targetType) return item;
    }
    return null;
  }

  PrayerTimeItem? get sunriseItem {
    for (final item in prayerTimesController.todayPrayers) {
      if (item.type == PrayerType.sunrise) return item;
    }
    return null;
  }

  PrayerTimeItem? get sunsetItem {
    for (final item in prayerTimesController.todayPrayers) {
      if (item.type == PrayerType.sunset) return item;
    }
    return null;
  }

  PrayerType _toPrayerType(SalatiPrayerKey key) {
    switch (key) {
      case SalatiPrayerKey.fajr:
        return PrayerType.fajr;
      case SalatiPrayerKey.dhuhr:
        return PrayerType.dhuhr;
      case SalatiPrayerKey.asr:
        return PrayerType.asr;
      case SalatiPrayerKey.maghrib:
        return PrayerType.maghrib;
      case SalatiPrayerKey.isha:
        return PrayerType.isha;
    }
  }

  Future<void> _recomputeTodayStatuses() async {
    final stored = await SalatiDatabase.getDailyPrayersForDate(userId, todayDateStr);
    final storedMap = {for (final r in stored) r.prayerKey: r};
    final now = DateTime.now();

    final Map<SalatiPrayerKey, DailyPrayerStatus> next = {};
    for (final key in SalatiPrayerKey.values) {
      final existing = storedMap[key];
      if (existing != null && existing.status == DailyPrayerStatus.prayed) {
        next[key] = DailyPrayerStatus.prayed;
        continue;
      }

      final timeItem = getPrayerTimeItem(key);
      if (timeItem == null) {
        next[key] = DailyPrayerStatus.notDue;
        continue;
      }

      if (now.isBefore(timeItem.dateTime)) {
        next[key] = DailyPrayerStatus.notDue;
      } else {
        final minutesSinceDue = now.difference(timeItem.dateTime).inMinutes;
        next[key] = minutesSinceDue >= 30
            ? DailyPrayerStatus.unconfirmed
            : DailyPrayerStatus.due;
      }
    }
    todayStatuses.assignAll(next);
  }

  Future<void> toggleDailyPrayer(SalatiPrayerKey key) async {
    final current = todayStatuses[key] ?? DailyPrayerStatus.notDue;
    final now = DateTime.now();
    final isMarkingPrayed = current != DailyPrayerStatus.prayed;

    final timeItem = getPrayerTimeItem(key);
    final fallbackStatus = (timeItem == null || now.isBefore(timeItem.dateTime))
        ? DailyPrayerStatus.notDue
        : (now.difference(timeItem.dateTime).inMinutes >= 30
            ? DailyPrayerStatus.unconfirmed
            : DailyPrayerStatus.due);

    final nextStatus = isMarkingPrayed ? DailyPrayerStatus.prayed : fallbackStatus;
    final record = DailyPrayerRecord(
      userId: userId,
      prayerDate: todayDateStr,
      prayerKey: key,
      status: nextStatus,
      prayedAt: isMarkingPrayed ? now.toIso8601String() : null,
      updatedAt: now.toIso8601String(),
      syncStatus: 0,
    );

    await SalatiDatabase.upsertDailyPrayer(record);
    todayStatuses[key] = nextStatus;
    await _loadMonthDailyPrayers(focusedCalendarMonth.value);
    await _recomputeAdherenceStats();
    SalatiSyncService.syncAllPending();
  }

  int get todayPrayedCount => todayStatuses.values
      .where((s) => s == DailyPrayerStatus.prayed)
      .length;

  double get todayDailyProgress => todayPrayedCount / 5.0;

  Future<void> _recomputeAdherenceStats() async {
    final now = DateTime.now();
    final weekStart = DateFormat('yyyy-MM-dd')
        .format(now.subtract(const Duration(days: 6)));
    final monthStart = DateFormat('yyyy-MM-dd')
        .format(now.subtract(const Duration(days: 29)));

    final weekRecords =
        await SalatiDatabase.getDailyPrayersInRange(userId, weekStart, todayDateStr);
    final monthRecords =
        await SalatiDatabase.getDailyPrayersInRange(userId, monthStart, todayDateStr);

    final weekPrayed =
        weekRecords.where((r) => r.status == DailyPrayerStatus.prayed).length;
    final monthPrayed =
        monthRecords.where((r) => r.status == DailyPrayerStatus.prayed).length;

    weeklyAdherence.value = (weekPrayed / (7 * 5)).clamp(0.0, 1.0);
    monthlyAdherence.value = (monthPrayed / (30 * 5)).clamp(0.0, 1.0);
  }

  PrayerNotificationConfig getNotificationConfig(SalatiPrayerKey key) {
    return notificationConfigs.firstWhere(
      (c) => c.prayerKey == key,
      orElse: () => PrayerNotificationConfig(
        userId: userId,
        prayerKey: key,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<void> updateNotificationConfig(PrayerNotificationConfig updated) async {
    final next = updated.copyWith(
      updatedAt: DateTime.now().toIso8601String(),
      syncStatus: 0,
    );
    await SalatiDatabase.upsertNotificationConfig(next);
    notificationConfigs.value = await SalatiDatabase.getOrInitNotifications(userId);

    // Mirror alarm toggle into PrayerTimesController if state differs
    final prayerType = _toPrayerType(updated.prayerKey);
    final currentEnabled =
        prayerTimesController.settings.value.enabledPrayers[prayerType.name] ?? false;
    if (currentEnabled != updated.enabled) {
      await prayerTimesController.togglePrayerAlarm(prayerType);
    }
    SalatiSyncService.syncAllPending();
  }

  // =========================================================================
  // 2. Qadha Prayers (قضاء الصلوات)
  // =========================================================================

  Future<void> saveInitialQadhaCounts(
    Map<SalatiPrayerKey, int> counts, {
    bool isFirstSetup = true,
  }) async {
    final now = DateTime.now().toIso8601String();
    for (final key in SalatiPrayerKey.values) {
      final existing = qadhaBalances.firstWhereOrNull((b) => b.prayerKey == key);
      final newInitial = (counts[key] ?? 0).clamp(0, 999999);
      final completed = existing?.completedCount ?? 0;
      final remaining = (newInitial - completed).clamp(0, 999999);

      await SalatiDatabase.upsertQadhaBalance(
        QadhaBalance(
          id: existing?.id,
          userId: userId,
          prayerKey: key,
          initialCount: newInitial,
          completedCount: completed,
          remainingCount: remaining,
          updatedAt: now,
          syncStatus: 0,
        ),
      );
    }

    if (isFirstSetup && !settings.value.hasCompletedQadhaSetup) {
      final updatedSettings = settings.value.copyWith(
        hasCompletedQadhaSetup: true,
        updatedAt: now,
        syncStatus: 0,
      );
      await SalatiDatabase.upsertSettings(updatedSettings);
      settings.value = updatedSettings;
    }

    qadhaBalances.value = await SalatiDatabase.getOrInitQadhaBalances(userId);
    SalatiSyncService.syncAllPending();
  }

  Future<void> logQadha(
    SalatiPrayerKey key,
    int count, {
    String? note,
    DateTime? date,
  }) async {
    if (count <= 0) return;
    final now = DateTime.now();
    final recordDate = DateFormat('yyyy-MM-dd').format(date ?? now);
    final clientOpId =
        '${userId}_${key.key}_${now.microsecondsSinceEpoch}';

    final record = QadhaRecord(
      clientOpId: clientOpId,
      userId: userId,
      prayerKey: key,
      count: count,
      recordDate: recordDate,
      note: note,
      isCorrection: false,
      createdAt: now.toIso8601String(),
      updatedAt: now.toIso8601String(),
      syncStatus: 0,
    );
    await SalatiDatabase.insertQadhaRecord(record);

    final current = qadhaBalances.firstWhere((b) => b.prayerKey == key);
    final nextCompleted = (current.completedCount + count).clamp(0, 999999);
    final nextRemaining =
        (current.initialCount - nextCompleted).clamp(0, 999999);

    await SalatiDatabase.upsertQadhaBalance(
      current.copyWith(
        completedCount: nextCompleted,
        remainingCount: nextRemaining,
        updatedAt: now.toIso8601String(),
        syncStatus: 0,
      ),
    );

    qadhaBalances.value = await SalatiDatabase.getOrInitQadhaBalances(userId);
    qadhaRecords.value = await SalatiDatabase.getQadhaRecords(userId);
    SalatiSyncService.syncAllPending();
  }

  /// Corrects a previous Qadha record by inserting an audit-preserving delta record.
  Future<void> correctQadhaRecord(
    QadhaRecord original,
    int correctedCount, {
    String? reason,
  }) async {
    final delta = correctedCount - original.count;
    if (delta == 0) return;

    final now = DateTime.now();
    final clientOpId =
        '${userId}_corr_${original.id ?? 0}_${now.microsecondsSinceEpoch}';
    final correctionRecord = QadhaRecord(
      clientOpId: clientOpId,
      userId: userId,
      prayerKey: original.prayerKey,
      count: delta,
      recordDate: original.recordDate,
      note: reason?.isNotEmpty == true
          ? 'تصحيح (${original.count} ← $correctedCount): $reason'
          : 'تصحيح سجل سابق (${original.count} ← $correctedCount)',
      isCorrection: true,
      parentRecordId: original.id,
      createdAt: now.toIso8601String(),
      updatedAt: now.toIso8601String(),
      syncStatus: 0,
    );
    await SalatiDatabase.insertQadhaRecord(correctionRecord);

    final current =
        qadhaBalances.firstWhere((b) => b.prayerKey == original.prayerKey);
    final nextCompleted = (current.completedCount + delta).clamp(0, 999999);
    final nextRemaining =
        (current.initialCount - nextCompleted).clamp(0, 999999);

    await SalatiDatabase.upsertQadhaBalance(
      current.copyWith(
        completedCount: nextCompleted,
        remainingCount: nextRemaining,
        updatedAt: now.toIso8601String(),
        syncStatus: 0,
      ),
    );

    qadhaBalances.value = await SalatiDatabase.getOrInitQadhaBalances(userId);
    qadhaRecords.value = await SalatiDatabase.getQadhaRecords(userId);
    SalatiSyncService.syncAllPending();
  }

  // =========================================================================
  // 3. Qadha Plan (خطة القضاء)
  // =========================================================================

  Future<void> updateQadhaPlan(QadhaPlan plan) async {
    final updated = plan.copyWith(
      updatedAt: DateTime.now().toIso8601String(),
      syncStatus: 0,
    );
    await SalatiDatabase.upsertQadhaPlan(updated);
    qadhaPlan.value = updated;
    SalatiSyncService.syncAllPending();
  }

  Future<void> applyDailyPreset(int dailyCount) async {
    final perPrayer = <SalatiPrayerKey, int>{};
    final base = dailyCount ~/ 5;
    int remainder = dailyCount % 5;
    for (final key in SalatiPrayerKey.values) {
      perPrayer[key] = base + (remainder > 0 ? 1 : 0);
      if (remainder > 0) remainder--;
    }
    final activeDaysCount = qadhaPlan.value.activeWeekdays.isEmpty
        ? 7
        : qadhaPlan.value.activeWeekdays.length;

    await updateQadhaPlan(
      qadhaPlan.value.copyWith(
        dailyTarget: dailyCount,
        perPrayerTargets: perPrayer,
        weeklyTarget: dailyCount * activeDaysCount,
        monthlyTarget: dailyCount * activeDaysCount * 4,
      ),
    );
  }

  int get todayQadhaDone => qadhaRecords
      .where((r) => r.recordDate == todayDateStr)
      .fold(0, (sum, r) => sum + r.count);

  int get weeklyQadhaDone {
    final cutoff = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 6)));
    return qadhaRecords
        .where((r) => r.recordDate.compareTo(cutoff) >= 0)
        .fold(0, (sum, r) => sum + r.count);
  }

  int get monthlyQadhaDone {
    final cutoff = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 29)));
    return qadhaRecords
        .where((r) => r.recordDate.compareTo(cutoff) >= 0)
        .fold(0, (sum, r) => sum + r.count);
  }

  // =========================================================================
  // 4. Reports & Calendar (التقارير والتقويم)
  // =========================================================================

  int get totalInitialQadha =>
      qadhaBalances.fold(0, (sum, b) => sum + b.initialCount);

  int get totalCompletedQadha =>
      qadhaBalances.fold(0, (sum, b) => sum + b.completedCount);

  int get totalRemainingQadha =>
      qadhaBalances.fold(0, (sum, b) => sum + b.remainingCount);

  double get overallQadhaProgress {
    if (totalInitialQadha <= 0) return totalCompletedQadha > 0 ? 1.0 : 0.0;
    return (totalCompletedQadha / totalInitialQadha).clamp(0.0, 1.0);
  }

  double get dailyAverageQadha {
    if (qadhaRecords.isEmpty) return 0.0;
    final uniqueDays = qadhaRecords.map((r) => r.recordDate).toSet().length;
    if (uniqueDays == 0) return 0.0;
    final sum = qadhaRecords.fold(0, (s, r) => s + r.count);
    return (sum / uniqueDays).clamp(0.0, 9999.0);
  }

  int? get estimatedDaysToFinish {
    if (totalRemainingQadha <= 0) return 0;
    final avg = dailyAverageQadha > 0
        ? dailyAverageQadha
        : qadhaPlan.value.dailyTarget.toDouble();
    if (avg <= 0) return null;
    return (totalRemainingQadha / avg).ceil();
  }

  Future<void> changeCalendarMonth(int deltaMonths) async {
    final current = focusedCalendarMonth.value;
    final next = DateTime(current.year, current.month + deltaMonths, 1);
    focusedCalendarMonth.value = next;
    await _loadMonthDailyPrayers(next);
  }

  Future<void> _loadMonthDailyPrayers(DateTime month) async {
    final start = DateFormat('yyyy-MM-dd')
        .format(DateTime(month.year, month.month, 1));
    final end = DateFormat('yyyy-MM-dd')
        .format(DateTime(month.year, month.month + 1, 0));
    monthDailyRecords.value =
        await SalatiDatabase.getDailyPrayersInRange(userId, start, end);
  }

  int prayedCountForDate(String dateStr) {
    return monthDailyRecords
        .where(
          (r) => r.prayerDate == dateStr && r.status == DailyPrayerStatus.prayed,
        )
        .length;
  }

  int qadhaCountForDate(String dateStr) {
    return qadhaRecords
        .where((r) => r.recordDate == dateStr)
        .fold(0, (sum, r) => sum + r.count);
  }

  // =========================================================================
  // 5. Marja & Fiqh (المرجع والأحكام)
  // =========================================================================

  SalatiMarja get selectedMarja => SalatiFiqhCatalog.maraji.firstWhere(
        (m) => m.id == settings.value.marjaId,
        orElse: () => SalatiFiqhCatalog.maraji.first,
      );

  Future<void> setMarja(int marjaId) async {
    final updated = settings.value.copyWith(
      marjaId: marjaId,
      updatedAt: DateTime.now().toIso8601String(),
      syncStatus: 0,
    );
    await SalatiDatabase.upsertSettings(updated);
    settings.value = updated;
    SalatiSyncService.syncAllPending();
  }

  List<SalatiFiqhRuling> get rulingsForSelectedMarja =>
      SalatiFiqhCatalog.rulingsForMarja(settings.value.marjaId);
}
