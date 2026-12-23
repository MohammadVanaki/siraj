import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controller/salati_controller.dart';

class SalatiReportsTab extends GetView<SalatiController> {
  const SalatiReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      final totalCompleted = controller.totalCompletedQadha;
      final totalRemaining = controller.totalRemainingQadha;
      final pct = (controller.overallQadhaProgress * 100).toStringAsFixed(1);
      final avg = controller.dailyAverageQadha.toStringAsFixed(1);
      final estDays = controller.estimatedDaysToFinish;

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildSummaryHero(
            scheme: scheme,
            totalCompleted: totalCompleted,
            totalRemaining: totalRemaining,
            pct: pct,
            avg: avg,
            estDays: estDays,
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: _metricCard(
                  scheme,
                  'إنجاز الأسبوع',
                  '${controller.weeklyQadhaDone} قضاء',
                  'التزام اليومية ${(controller.weeklyAdherence.value * 100).round()}%',
                ),
              ),
              const Gap(10),
              Expanded(
                child: _metricCard(
                  scheme,
                  'إنجاز الشهر',
                  '${controller.monthlyQadhaDone} قضاء',
                  'التزام اليومية ${(controller.monthlyAdherence.value * 100).round()}%',
                ),
              ),
            ],
          ),
          const Gap(18),
          _buildPersonalCalendar(scheme),
        ],
      );
    });
  }

  Widget _buildSummaryHero({
    required ColorScheme scheme,
    required int totalCompleted,
    required int totalRemaining,
    required String pct,
    required String avg,
    required int? estDays,
  }) {
    final estText = estDays == null
        ? 'حدد خطة أو ابدأ بالتسجيل لحساب المدة'
        : estDays == 0
            ? 'أتممت جميع الفوائت المسجلة، تقبل الله!'
            : 'المدة المتوقعة للإتمام: نحو $estDays يوماً';

    final isDark = Theme.of(Get.context!).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withAlpha(10) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(16)
              : Colors.grey.withAlpha(38),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ملخص الأداء العام',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
          const Gap(8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: controller.overallQadhaProgress,
              minHeight: 9,
              backgroundColor: scheme.onSurface.withAlpha(22),
              valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
            ),
          ),
          const Gap(14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniStat('المقضي', '$totalCompleted', scheme),
              _miniStat('المتبقي', '$totalRemaining', scheme),
              _miniStat('المعدل اليومي', avg, scheme),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: scheme.onPrimary),
              const Gap(8),
              Expanded(
                child: Text(
                  estText,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, ColorScheme scheme) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: scheme.onPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: scheme.onSurface.withAlpha(160),
          ),
        ),
      ],
    );
  }

  Widget _metricCard(
    ColorScheme scheme,
    String title,
    String primary,
    String secondary,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.onSurface.withAlpha(8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.onSurface.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurface.withAlpha(160),
            ),
          ),
          const Gap(4),
          Text(
            primary,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Gap(2),
          Text(
            secondary,
            style: TextStyle(fontSize: 11.5, color: scheme.onPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalCalendar(ColorScheme scheme) {
    final month = controller.focusedCalendarMonth.value;
    final monthTitle = DateFormat('MMMM yyyy', 'ar').format(month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.onSurface.withAlpha(8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.onSurface.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'التقويم الشخصي',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => controller.changeCalendarMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                monthTitle,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              IconButton(
                onPressed: () => controller.changeCalendarMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const Gap(8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (_, index) {
              final day = index + 1;
              final dateStr = DateFormat('yyyy-MM-dd')
                  .format(DateTime(month.year, month.month, day));
              final prayed = controller.prayedCountForDate(dateStr);
              final qadha = controller.qadhaCountForDate(dateStr);
              final hasActivity = prayed > 0 || qadha > 0;

              return Container(
                decoration: BoxDecoration(
                  color: hasActivity
                      ? scheme.onPrimary.withAlpha(prayed == 5 ? 45 : 22)
                      : scheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasActivity
                        ? scheme.onPrimary.withAlpha(95)
                        : scheme.onSurface.withAlpha(18),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (hasActivity)
                      Text(
                        qadha > 0 ? '$prayed✓ +$qadha' : '$prayed/5',
                        style: TextStyle(
                          fontSize: 8.5,
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
