import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../controller/salati_controller.dart';
import '../../model/qadha_models.dart';
import '../../model/salati_prayer_key.dart';

class QadhaPrayersTab extends GetView<SalatiController> {
  const QadhaPrayersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      final needsSetup = !controller.settings.value.hasCompletedQadhaSetup;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (needsSetup) ...[
            _buildInitialSetupBanner(context, scheme),
            const Gap(14),
          ],
          _buildQuickLogCard(context, scheme),
          const Gap(16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'رصيد قضاء الصلوات',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: scheme.onPrimary),
                onPressed: () => _showEditBalancesDialog(context, scheme),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('تعديل الأعداد الأولية'),
              ),
            ],
          ),
          const Gap(6),
          ...controller.qadhaBalances.map(
            (balance) => _buildBalanceCard(context, scheme, balance),
          ),
          const Gap(16),
          const Text(
            'سجل عمليات القضاء',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          if (controller.qadhaRecords.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withAlpha(10)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withAlpha(16)
                      : Colors.grey.withAlpha(38),
                ),
              ),
              child: Text(
                'لم يتم تسجيل صلوات قضاء بعد. استخدم بطاقة التسجيل السريع أعلاه.',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurface.withAlpha(150)),
              ),
            )
          else
            ...controller.qadhaRecords
                .take(25)
                .map((record) => _buildRecordTile(context, scheme, record)),
        ],
      );
    });
  }

  Color _fgOn(Color bg) {
    return bg.computeLuminance() > 0.55
        ? const Color(0xFF1A1717)
        : Colors.white;
  }

  Widget _buildInitialSetupBanner(BuildContext context, ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.onPrimary.withAlpha(isDark ? 26 : 18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.onPrimary.withAlpha(85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withAlpha(isDark ? 35 : 24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  color: scheme.onPrimary,
                  size: 19,
                ),
              ),
              const Gap(8),
              const Expanded(
                child: Text(
                  'إنشاء ملف قضاء الصلوات',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
          const Gap(8),
          Text(
            'أدخل العدد التقريبي للصلوات الفائتة لكل صلاة لبدء خطة القضاء ومتابعة التقدم.',
            style: TextStyle(
              fontSize: 12.5,
              color: scheme.onSurface.withAlpha(185),
            ),
          ),
          const Gap(12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.onPrimary,
              foregroundColor: _fgOn(scheme.onPrimary),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _showEditBalancesDialog(context, scheme),
            icon: const Icon(Icons.add_task_rounded, size: 18),
            label: const Text(
              'إدخال أعداد الفوائت الآن',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLogCard(BuildContext context, ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedPrayer = SalatiPrayerKey.fajr.obs;
    final count = 1.obs;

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
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, color: scheme.onPrimary),
                const Gap(6),
                const Text(
                  'تسجيل سريع لقضاء الصلاة',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const Gap(10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: SalatiPrayerKey.values.map((key) {
                final isSelected = selectedPrayer.value == key;
                return ChoiceChip(
                  label: Text(
                    key.shortName,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: scheme.onPrimary.withAlpha(isDark ? 42 : 24),
                  backgroundColor: isDark
                      ? Colors.white.withAlpha(10)
                      : Colors.grey.withAlpha(18),
                  checkmarkColor: scheme.onPrimary,
                  side: BorderSide(
                    color: isSelected
                        ? scheme.onPrimary.withAlpha(130)
                        : Colors.transparent,
                  ),
                  onSelected: (_) => selectedPrayer.value = key,
                );
              }).toList(),
            ),
            const Gap(12),
            Row(
              children: [
                const Text(
                  'العدد:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Gap(10),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white.withAlpha(12)
                        : scheme.onPrimary.withAlpha(16),
                    foregroundColor: scheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: count.value > 1 ? () => count.value-- : null,
                  icon: const Icon(Icons.remove, size: 18),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '${count.value}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white.withAlpha(12)
                        : scheme.onPrimary.withAlpha(16),
                    foregroundColor: scheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => count.value++,
                  icon: const Icon(Icons.add, size: 18),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => count.value += 5,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.onPrimary.withAlpha(isDark ? 32 : 20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: scheme.onPrimary.withAlpha(65),
                      ),
                    ),
                    child: Text(
                      '+5',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Gap(14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.onPrimary,
                  foregroundColor: _fgOn(scheme.onPrimary),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  await controller.logQadha(selectedPrayer.value, count.value);
                  messenger?.hideCurrentSnackBar();
                  messenger?.showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم تسجيل ${count.value} ${selectedPrayer.value.arabicName} قضاءً',
                      ),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  'تأكيد قضاء ${count.value} ${selectedPrayer.value.shortName}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(
    BuildContext context,
    ColorScheme scheme,
    QadhaBalance balance,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (balance.progress * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withAlpha(10) : Colors.white,
        borderRadius: BorderRadius.circular(14),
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
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withAlpha(isDark ? 32 : 20),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  balance.prayerKey.icon,
                  color: scheme.onPrimary,
                  size: 18,
                ),
              ),
              const Gap(8),
              Text(
                balance.prayerKey.arabicName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Text(
                '$pct%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
          const Gap(8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: balance.progress,
              minHeight: 7,
              backgroundColor: scheme.onSurface.withAlpha(22),
              valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
            ),
          ),
          const Gap(10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statText('الأولي', balance.initialCount, scheme),
              _statText('المقضي', balance.completedCount, scheme),
              _statText('المتبقي', balance.remainingCount, scheme, bold: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statText(
    String label,
    int value,
    ColorScheme scheme, {
    bool bold = false,
  }) {
    return Text(
      '$label: $value',
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: bold ? scheme.onPrimary : scheme.onSurface.withAlpha(180),
      ),
    );
  }

  Widget _buildRecordTile(
    BuildContext context,
    ColorScheme scheme,
    QadhaRecord record,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCorr = record.isCorrection;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withAlpha(10) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(16)
              : Colors.grey.withAlpha(38),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCorr ? Icons.history_edu_rounded : Icons.done_all_rounded,
            color: isCorr ? Colors.orange.shade700 : Colors.green.shade600,
            size: 20,
          ),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.prayerKey.arabicName} (${record.count > 0 ? '+${record.count}' : record.count})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  record.note ?? 'تاريخ: ${record.recordDate}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: scheme.onSurface.withAlpha(155),
                  ),
                ),
              ],
            ),
          ),
          if (!isCorr)
            IconButton(
              tooltip: 'تصحيح السجل',
              onPressed: () => _showCorrectionDialog(context, scheme, record),
              icon: const Icon(Icons.edit_note_rounded, size: 20),
            ),
        ],
      ),
    );
  }

  void _showEditBalancesDialog(BuildContext context, ColorScheme scheme) {
    final controllers = {
      for (final b in controller.qadhaBalances)
        b.prayerKey: TextEditingController(text: b.initialCount.toString()),
    };

    Get.dialog(
      AlertDialog(
        title: const Text('إعداد أعداد الصلوات الفائتة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: SalatiPrayerKey.values.map((key) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: controllers[key],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: key.arabicName,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: scheme.onSurface.withAlpha(180),
            ),
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.onPrimary,
              foregroundColor: _fgOn(scheme.onPrimary),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final map = <SalatiPrayerKey, int>{};
              for (final entry in controllers.entries) {
                map[entry.key] = int.tryParse(entry.value.text.trim()) ?? 0;
              }
              await controller.saveInitialQadhaCounts(map, isFirstSetup: true);
              Get.back();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showCorrectionDialog(
    BuildContext context,
    ColorScheme scheme,
    QadhaRecord record,
  ) {
    final countCtrl = TextEditingController(text: record.count.toString());
    final noteCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('تصحيح سجل ${record.prayerKey.shortName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'سيتم حفظ سجل تعديل منفصل للحفاظ على سجل التغييرات.',
              style: TextStyle(fontSize: 12),
            ),
            const Gap(10),
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'العدد الصحيح',
                border: OutlineInputBorder(),
              ),
            ),
            const Gap(10),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'سبب التصحيح (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final corrected =
                  int.tryParse(countCtrl.text.trim()) ?? record.count;
              await controller.correctQadhaRecord(
                record,
                corrected,
                reason: noteCtrl.text.trim(),
              );
              Get.back();
            },
            child: const Text('تأكيد التصحيح'),
          ),
        ],
      ),
    );
  }
}
