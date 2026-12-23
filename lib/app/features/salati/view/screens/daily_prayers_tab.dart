import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/features/prayer_times/model/prayer_city_model.dart';
import 'package:mawsueat/app/features/prayer_times/model/prayer_settings_model.dart';
import '../../controller/salati_controller.dart';
import '../../model/qadha_models.dart';
import '../../model/salati_prayer_key.dart';

class DailyPrayersTab extends GetView<SalatiController> {
  const DailyPrayersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        await controller.prayerTimesController.refreshLocation();
        await controller.loadAllData();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildMotivationalHeader(context, scheme),
          const Gap(12),
          _buildAdherenceSummaryCard(context, scheme),
          const Gap(12),
          _buildLocationAndSunCard(context, scheme),
          const Gap(16),
          Text(
            'الصلوات الخمس اليومية',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Gap(8),
          ...SalatiPrayerKey.values.map(
            (key) => _buildPrayerCard(context, scheme, key),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalHeader(BuildContext context, ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      final prayed = controller.todayPrayedCount;
      final progress = controller.todayDailyProgress;
      final next = controller.prayerTimesController.nextPrayer.value;
      final countdown = controller.prayerTimesController.countdownString.value;

      final headerFg = isDark ? scheme.onSurface : Colors.white;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Color(0xFF282424), Color(0xFF1F1C1C)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                )
              : LinearGradient(
                  colors: [
                    scheme.onPrimary.withAlpha(235),
                    scheme.onPrimary.withAlpha(175),
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
          borderRadius: BorderRadius.circular(18),
          border: isDark
              ? Border.all(color: scheme.onPrimary.withAlpha(55))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'متابعة الصلوات اليومية',
                  style: TextStyle(
                    color: headerFg,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? scheme.onPrimary.withAlpha(32)
                        : Colors.white.withAlpha(45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$prayed / 5 صلوات',
                    style: TextStyle(
                      color: isDark ? scheme.onPrimary : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: isDark
                    ? Colors.white.withAlpha(25)
                    : Colors.white.withAlpha(60),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? scheme.onPrimary : Colors.white,
                ),
              ),
            ),
            if (next != null) ...[
              const Gap(12),
              Row(
                children: [
                  Icon(
                    Icons.access_time_filled_rounded,
                    color: isDark ? scheme.onPrimary : Colors.white,
                    size: 16,
                  ),
                  const Gap(6),
                  Text(
                    'الصلاة القادمة: ${next.arabicName} بعد $countdown',
                    style: TextStyle(
                      color: headerFg,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildLocationAndSunCard(BuildContext context, ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      final ptc = controller.prayerTimesController;
      final sunrise = controller.sunriseItem?.formattedTime ?? '--:--';
      final sunset = controller.sunsetItem?.formattedTime ?? '--:--';

      return Container(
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
          children: [
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: scheme.onPrimary, size: 20),
                const Gap(6),
                Expanded(
                  child: Text(
                    '${ptc.locationCityName.value} • ${ptc.settings.value.methodType.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: scheme.onPrimary),
                  onPressed: () => _showLocationAndMethodSheet(context, scheme),
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('تعديل', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _sunChip(Icons.wb_sunny_outlined, 'الشروق', sunrise, scheme),
                _sunChip(Icons.wb_twilight_rounded, 'الغروب', sunset, scheme),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _sunChip(
    IconData icon,
    String label,
    String value,
    ColorScheme scheme,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onPrimary),
        const Gap(6),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12.5,
            color: scheme.onSurface.withAlpha(170),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPrayerCard(
    BuildContext context,
    ColorScheme scheme,
    SalatiPrayerKey key,
  ) {
    return Obx(() {
      final status = controller.todayStatuses[key] ?? DailyPrayerStatus.notDue;
      final timeItem = controller.getPrayerTimeItem(key);
      final notif = controller.getNotificationConfig(key);
      final isPrayed = status == DailyPrayerStatus.prayed;
      final badgeColor = status.badgeColor(scheme);

      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isPrayed
              ? Colors.green.withAlpha(isDark ? 24 : 16)
              : (isDark ? Colors.white.withAlpha(10) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isPrayed
                ? Colors.green.withAlpha(90)
                : (isDark
                      ? Colors.white.withAlpha(16)
                      : Colors.grey.withAlpha(38)),
          ),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: () => controller.toggleDailyPrayer(key),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPrayed
                      ? Colors.green.shade600
                      : scheme.onPrimary.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPrayed ? Icons.check_rounded : key.icon,
                  color: isPrayed ? Colors.white : scheme.onPrimary,
                  size: 20,
                ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: InkWell(
                onTap: () => controller.toggleDailyPrayer(key),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          key.arabicName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const Gap(8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withAlpha(28),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            status.arabicLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(4),
                    Text(
                      'الوقت: ${timeItem?.formattedTime ?? '--:--'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withAlpha(165),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'إعدادات التنبيه',
              onPressed: () => _showNotificationConfigSheet(context, notif, scheme),
              icon: Icon(
                notif.enabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                color: notif.enabled
                    ? scheme.onPrimary
                    : scheme.onSurface.withAlpha(110),
                size: 21,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAdherenceSummaryCard(BuildContext context, ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      final weeklyPct = (controller.weeklyAdherence.value * 100).round();
      final monthlyPct = (controller.monthlyAdherence.value * 100).round();

      return Container(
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
            const Text(
              'نسبة الالتزام بالصلوات اليومية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const Gap(10),
            Row(
              children: [
                Expanded(
                  child: _adherenceTile('التزام اليوم', '${(controller.todayDailyProgress * 100).round()}%', scheme),
                ),
                const Gap(8),
                Expanded(
                  child: _adherenceTile('الأسبوعي', '$weeklyPct%', scheme),
                ),
                const Gap(8),
                Expanded(
                  child: _adherenceTile('الشهري', '$monthlyPct%', scheme),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _adherenceTile(String label, String value, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: scheme.onPrimary,
            ),
          ),
          const Gap(2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: scheme.onSurface.withAlpha(160),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationConfigSheet(
    BuildContext context,
    PrayerNotificationConfig initial,
    ColorScheme scheme,
  ) {
    var enabled = initial.enabled;
    var reminderMinutes = initial.reminderAfterMinutes;
    var soundMode = initial.soundMode;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (ctx, setState) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تنبيه ${initial.prayerKey.arabicName}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Gap(12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تفعيل إشعار دخول الوقت'),
                  value: enabled,
                  onChanged: (v) => setState(() => enabled = v),
                ),
                const Gap(8),
                const Text(
                  'تذكير إضافي بعد دخول الوقت:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  children: [0, 10, 15, 30, 45].map((mins) {
                    final selected = reminderMinutes == mins;
                    return ChoiceChip(
                      label: Text(
                        mins == 0 ? 'بدون' : 'بعد $mins د',
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? scheme.onPrimary : scheme.onSurface,
                        ),
                      ),
                      selected: selected,
                      selectedColor: scheme.onPrimary.withAlpha(32),
                      checkmarkColor: scheme.onPrimary,
                      onSelected: (_) => setState(() => reminderMinutes = mins),
                    );
                  }).toList(),
                ),
                const Gap(12),
                const Text(
                  'نمط الصوت:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  children: PrayerSoundMode.values.map((mode) {
                    final selected = soundMode == mode;
                    return ChoiceChip(
                      label: Text(
                        mode.arabicLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? scheme.onPrimary : scheme.onSurface,
                        ),
                      ),
                      selected: selected,
                      selectedColor: scheme.onPrimary.withAlpha(32),
                      checkmarkColor: scheme.onPrimary,
                      onSelected: (_) => setState(() => soundMode = mode),
                    );
                  }).toList(),
                ),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateNotificationConfig(
                        initial.copyWith(
                          enabled: enabled,
                          reminderAfterMinutes: reminderMinutes,
                          soundMode: soundMode,
                        ),
                      );
                      Get.back();
                    },
                    child: const Text('حفظ إعدادات التنبيه'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void _showLocationAndMethodSheet(BuildContext context, ColorScheme scheme) {
    final ptc = controller.prayerTimesController;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'الموقع وطريقة الحساب الفقهي',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const Gap(12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.my_location_rounded, color: scheme.onPrimary),
                title: const Text('تحديد الموقع تلقائياً (GPS)'),
                onTap: () async {
                  Get.back();
                  await ptc.useAutoLocation();
                },
              ),
              const Divider(),
              const Text(
                'طريقة الحساب المعتمدة:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const Gap(8),
              ...PrayerCalculationMethodType.values.map((m) {
                final selected = ptc.settings.value.methodType == m;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurface.withAlpha(130),
                  ),
                  title: Text(m.title, style: const TextStyle(fontSize: 13)),
                  selected: selected,
                  onTap: () async {
                    await ptc.setCalculationMethod(m);
                    Get.back();
                  },
                );
              }),
              const Divider(),
              const Text(
                'أو اختيار مدينة يدوياً:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const Gap(8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: PrayerCityModel.presetCities.take(16).map((city) {
                  return ActionChip(
                    label: Text(city.name, style: const TextStyle(fontSize: 12)),
                    onPressed: () async {
                      await ptc.setManualCity(city);
                      Get.back();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
