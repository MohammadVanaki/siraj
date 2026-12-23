import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../controller/salati_controller.dart';
import '../../model/salati_prayer_key.dart';

class QadhaPlanTab extends GetView<SalatiController> {
  const QadhaPlanTab({super.key});

  static const Map<int, String> _weekdayNames = {
    6: 'السبت',
    7: 'الأحد',
    1: 'الاثنين',
    2: 'الثلاثاء',
    3: 'الأربعاء',
    4: 'الخميس',
    5: 'الجمعة',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      final plan = controller.qadhaPlan.value;
      final todayDone = controller.todayQadhaDone;
      final weeklyDone = controller.weeklyQadhaDone;
      final monthlyDone = controller.monthlyQadhaDone;

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildProgressCard(
            scheme: scheme,
            todayDone: todayDone,
            dailyTarget: plan.dailyTarget,
            weeklyDone: weeklyDone,
            weeklyTarget: plan.weeklyTarget,
            monthlyDone: monthlyDone,
            monthlyTarget: plan.monthlyTarget,
          ),
          const Gap(18),
          const Text(
            'الخطط الجاهزة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          Row(
            children: [
              _presetButton(
                scheme: scheme,
                label: 'صلاة واحدة / يوم',
                value: 1,
                selected: plan.dailyTarget == 1,
              ),
              const Gap(8),
              _presetButton(
                scheme: scheme,
                label: '5 صلوات / يوم',
                value: 5,
                selected: plan.dailyTarget == 5,
              ),
              const Gap(8),
              _presetButton(
                scheme: scheme,
                label: '10 صلوات / يوم',
                value: 10,
                selected: plan.dailyTarget == 10,
              ),
            ],
          ),
          const Gap(18),
          const Text(
            'تحديد العدد اليومي لكل صلاة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          ...SalatiPrayerKey.values.map((key) {
            final currentVal = plan.perPrayerTargets[key] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.onSurface.withAlpha(8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(key.icon, size: 19, color: scheme.onPrimary),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      key.arabicName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    onPressed: currentVal > 0
                        ? () => _updatePerPrayer(key, currentVal - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                  ),
                  Text(
                    '$currentVal',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _updatePerPrayer(key, currentVal + 1),
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                  ),
                ],
              ),
            );
          }),
          const Gap(16),
          const Text(
            'أيام تنفيذ القضاء في الأسبوع',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _weekdayNames.entries.map((entry) {
              final active = plan.activeWeekdays.contains(entry.key);
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return FilterChip(
                label: Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    color: active ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
                selected: active,
                selectedColor: scheme.onPrimary.withAlpha(isDark ? 42 : 24),
                backgroundColor:
                    isDark ? Colors.white.withAlpha(10) : Colors.white,
                checkmarkColor: scheme.onPrimary,
                side: BorderSide(
                  color: active
                      ? scheme.onPrimary.withAlpha(130)
                      : (isDark
                            ? Colors.white.withAlpha(16)
                            : Colors.grey.withAlpha(38)),
                ),
                onSelected: (selected) {
                  final nextDays = List<int>.from(plan.activeWeekdays);
                  if (selected && !nextDays.contains(entry.key)) {
                    nextDays.add(entry.key);
                  } else if (!selected && nextDays.length > 1) {
                    nextDays.remove(entry.key);
                  }
                  final weekly = plan.dailyTarget * nextDays.length;
                  controller.updateQadhaPlan(
                    plan.copyWith(
                      activeWeekdays: nextDays,
                      weeklyTarget: weekly,
                      monthlyTarget: weekly * 4,
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ],
      );
    });
  }

  Widget _buildProgressCard({
    required ColorScheme scheme,
    required int todayDone,
    required int dailyTarget,
    required int weeklyDone,
    required int weeklyTarget,
    required int monthlyDone,
    required int monthlyTarget,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.onSurface.withAlpha(10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.onSurface.withAlpha(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'متابعة خطة القضاء',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Gap(12),
          _goalBar('الهدف اليومي', todayDone, dailyTarget, scheme),
          const Gap(10),
          _goalBar('الهدف الأسبوعي', weeklyDone, weeklyTarget, scheme),
          const Gap(10),
          _goalBar('الهدف الشهري', monthlyDone, monthlyTarget, scheme),
        ],
      ),
    );
  }

  Widget _goalBar(
    String title,
    int done,
    int target,
    ColorScheme scheme,
  ) {
    final safeTarget = target <= 0 ? 1 : target;
    final progress = (done / safeTarget).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 13)),
            Text(
              '$done / $target',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: scheme.onPrimary,
              ),
            ),
          ],
        ),
        const Gap(4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: scheme.onSurface.withAlpha(22),
            valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
          ),
        ),
      ],
    );
  }

  Widget _presetButton({
    required ColorScheme scheme,
    required String label,
    required int value,
    required bool selected,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => controller.applyDailyPreset(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? scheme.onPrimary
                : scheme.onSurface.withAlpha(10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? scheme.onPrimary
                  : scheme.onSurface.withAlpha(25),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: selected
                  ? (scheme.onPrimary.computeLuminance() > 0.55
                        ? const Color(0xFF1A1717)
                        : Colors.white)
                  : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  void _updatePerPrayer(SalatiPrayerKey key, int newValue) {
    final plan = controller.qadhaPlan.value;
    final nextMap = Map<SalatiPrayerKey, int>.from(plan.perPrayerTargets);
    nextMap[key] = newValue;
    final dailyTotal = nextMap.values.fold(0, (s, v) => s + v);
    final daysCount =
        plan.activeWeekdays.isEmpty ? 7 : plan.activeWeekdays.length;

    controller.updateQadhaPlan(
      plan.copyWith(
        perPrayerTargets: nextMap,
        dailyTarget: dailyTotal,
        weeklyTarget: dailyTotal * daysCount,
        monthlyTarget: dailyTotal * daysCount * 4,
      ),
    );
  }
}
