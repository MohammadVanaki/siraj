import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/common/widgets/custom_app_bar.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';
import '../../controller/salati_controller.dart';
import 'daily_prayers_tab.dart';
import 'qadha_prayers_tab.dart';
import 'qadha_plan_tab.dart';
import 'salati_reports_tab.dart';
import 'salati_fiqh_page.dart';

class SalatiPage extends GetView<SalatiController> {
  const SalatiPage({super.key});

  static const _tabs = [
    (label: 'اليومية', icon: Icons.mosque_outlined),
    (label: 'القضاء', icon: Icons.restore_outlined),
    (label: 'الخطة', icon: Icons.event_note_outlined),
    (label: 'التقارير', icon: Icons.insights_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = scheme.onPrimary;

    const pages = [
      DailyPrayersTab(),
      QadhaPrayersTab(),
      QadhaPlanTab(),
      SalatiReportsTab(),
    ];

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: CustomAppBar(
        centerTitle: false,
        titleWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'صلاتي',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: scheme.onSurface,
              ),
            ),
            Text(
              'صلاتي؛ رفيقك في طريق العبودية',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          Obx(
            () => ZoomTapAnimation(
              onTap: controller.isSyncing.value
                  ? null
                  : () => controller.syncNow(),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(20)
                      : brandColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: controller.isSyncing.value
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: brandColor,
                        ),
                      )
                    : Icon(
                        Icons.cloud_sync_outlined,
                        size: 18,
                        color: brandColor,
                      ),
              ),
            ),
          ),
          ZoomTapAnimation(
            onTap: () => Get.to(() => const SalatiFiqhPage()),
            child: Container(
              margin: const EdgeInsets.only(
                left: 10,
                right: 4,
                top: 8,
                bottom: 8,
              ),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withAlpha(20)
                    : brandColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: brandColor,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Segmented Tab Switcher (matching ChellehPage)
          Obx(() {
            final currentIndex = controller.currentTabIndex.value;
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E2226)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final tab = _tabs[index];
                  final isSelected = currentIndex == index;
                  final activeFg = brandColor.computeLuminance() > 0.55
                      ? const Color(0xFF1A1717)
                      : Colors.white;

                  return Expanded(
                    child: ZoomTapAnimation(
                      onTap: () => controller.setTabIndex(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? brandColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: brandColor.withAlpha(55),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tab.icon,
                              size: 15,
                              color: isSelected
                                  ? activeFg
                                  : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[700]),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                tab.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? activeFg
                                      : (isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[700]),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return IndexedStack(
                index: controller.currentTabIndex.value,
                children: pages,
              );
            }),
          ),
        ],
      ),
    );
  }
}
