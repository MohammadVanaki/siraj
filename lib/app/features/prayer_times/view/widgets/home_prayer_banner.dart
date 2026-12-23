import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:mawsueat/app/core/routes/routes.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';
import '../../controller/daily_deeds_controller.dart';
import '../../controller/prayer_times_controller.dart';
import '../../model/daily_deed_model.dart';

class HomePrayerBanner extends StatelessWidget {
  const HomePrayerBanner({super.key});

  static final Map<int, Map<String, String>> _dailyDhikr = {
    DateTime.saturday: {
      'day': 'السبت',
      'dhikr': 'يَا رَبَّ الْعَالَمِينَ',
    },
    DateTime.sunday: {
      'day': 'الأحد',
      'dhikr': 'يَا ذَا الْجَلالِ وَ الإِكْرَامِ',
    },
    DateTime.monday: {
      'day': 'الإثنين',
      'dhikr': 'يَا قَاضِيَ الْحَاجَاتِ',
    },
    DateTime.tuesday: {
      'day': 'الثلاثاء',
      'dhikr': 'يَا أَرْحَمَ الرَّاحِمِينَ',
    },
    DateTime.wednesday: {
      'day': 'الأربعاء',
      'dhikr': 'يَا حَيُّ يَا قَيُّومُ',
    },
    DateTime.thursday: {
      'day': 'الخميس',
      'dhikr': 'لا إِلَهَ إِلا اللَّهُ الْمَلِكُ الْحَقُّ الْمُبِينُ',
    },
    DateTime.friday: {
      'day': 'الجمعة',
      'dhikr': 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَ آلِ مُحَمَّدٍ',
    },
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (!Get.isRegistered<PrayerTimesController>()) {
      Get.put(PrayerTimesController());
    }
    final controller = PrayerTimesController.to;
    final deedsController = DailyDeedsController.to;

    return Obx(() {
      final next = controller.nextPrayer.value;
      if (next == null) return const SizedBox.shrink();

      final isAdhan = next.isAdhan;
      final prayerLabel = isAdhan ? 'أذان ${next.arabicName}' : next.arabicName;

      final now = DateTime.now();
      final hijri = HijriCalendar.now();
      final dayInfo = _dailyDhikr[now.weekday] ?? {
        'day': 'اليوم',
        'dhikr': 'لا إِلَهَ إِلا اللَّهُ',
      };
      final dayName = dayInfo['day']!;
      final dhikr = dayInfo['dhikr']!;
      final hijriFormatted = '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ';

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1F2428)
              : colorScheme.onPrimary.withAlpha(16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.onPrimary.withAlpha(isDark ? 50 : 32),
            width: 1.2,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: colorScheme.onPrimary.withAlpha(10),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Row: Hijri Date & Location Horizon
            ZoomTapAnimation(
              onTap: () => Get.toNamed(Routes.prayerTimes),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 14,
                          color: colorScheme.onPrimary,
                        ),
                        const Gap(5),
                        Flexible(
                          child: Text(
                            '$dayName، $hijriFormatted',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              fontFamily: 'IBMPlexSansArabic',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(8),
                  // City Horizon Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.onPrimary.withAlpha(isDark ? 35 : 22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 11,
                          color: colorScheme.onPrimary,
                        ),
                        const Gap(3),
                        Text(
                          controller.locationCityName.value,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimary,
                            fontFamily: 'IBMPlexSansArabic',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Gap(8),

              // 2. Unified Panel: Dhikr of the day + Daily Deeds (أعمال اليوم)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(10)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withAlpha(16)
                        : colorScheme.onPrimary.withAlpha(20),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'ذِكر اليوم: ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimary,
                              fontFamily: 'IBMPlexSansArabic',
                            ),
                          ),
                          Expanded(
                            child: Text(
                              dhikr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withAlpha(220),
                                fontFamily: 'IBMPlexSansArabic',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      final deeds = deedsController.deeds;
                      final isLoadingDeeds = deedsController.isLoading.value;
                      final isExpanded = deedsController.isExpanded.value;

                      if (!isLoadingDeeds && deeds.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final summaryText = isLoadingDeeds
                          ? 'جاري تحميل أعمال اليوم...'
                          : deeds.map((e) => e.title).join(' • ');

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white.withAlpha(16)
                                : colorScheme.onPrimary.withAlpha(18),
                          ),
                          Material(
                            color: Colors.transparent,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(10),
                            ),
                            child: InkWell(
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(10),
                              ),
                              onTap: isLoadingDeeds
                                  ? null
                                  : deedsController.toggleExpanded,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'أعمال اليوم: ',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.onPrimary,
                                            fontFamily: 'IBMPlexSansArabic',
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            isExpanded
                                                ? 'أعمال يوم $dayName'
                                                : summaryText,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.onSurface
                                                  .withAlpha(220),
                                              fontFamily: 'IBMPlexSansArabic',
                                            ),
                                          ),
                                        ),
                                        if (!isLoadingDeeds) ...[
                                          const Gap(6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colorScheme.onPrimary
                                                  .withAlpha(isDark ? 35 : 20),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${deeds.length}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.onPrimary,
                                                fontFamily:
                                                    'IBMPlexSansArabic',
                                              ),
                                            ),
                                          ),
                                          const Gap(4),
                                          AnimatedRotation(
                                            turns: isExpanded ? 0.5 : 0.0,
                                            duration: const Duration(
                                              milliseconds: 420,
                                            ),
                                            curve: Curves.easeInOutCubic,
                                            child: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 16,
                                              color: colorScheme.onPrimary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 420,
                                      ),
                                      curve: Curves.easeInOutCubic,
                                      alignment: Alignment.topCenter,
                                      child: isExpanded && !isLoadingDeeds
                                          ? Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Gap(8),
                                                Divider(
                                                  height: 1,
                                                  color: isDark
                                                      ? Colors.white.withAlpha(
                                                          16,
                                                        )
                                                      : colorScheme.onPrimary
                                                          .withAlpha(22),
                                                ),
                                                const Gap(8),
                                                ...List.generate(deeds.length, (
                                                  index,
                                                ) {
                                                  final deed = deeds[index];
                                                  return _buildDropdownDeedItem(
                                                    deed: deed,
                                                    index: index,
                                                    isLast:
                                                        index ==
                                                        deeds.length - 1,
                                                    colorScheme: colorScheme,
                                                    isDark: isDark,
                                                  );
                                                }),
                                              ],
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              const Gap(10),

              // 3. Bottom Row: Prayer icon, prayer name, countdown, and exact time
              ZoomTapAnimation(
                onTap: () => Get.toNamed(Routes.prayerTimes),
                child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6.5),
                    decoration: BoxDecoration(
                      color: colorScheme.onPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      next.iconAsset,
                      width: 13,
                      height: 13,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      'القادم: $prayerLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                        fontFamily: 'IBMPlexSansArabic',
                      ),
                    ),
                  ),
                  // Countdown badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withAlpha(15)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withAlpha(20)
                            : Colors.grey.withAlpha(40),
                      ),
                    ),
                    child: Obx(
                      () => Text(
                        controller.countdownString.value,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimary,
                          fontFamily: 'IBMPlexSansArabic',
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const Gap(6),
                  Text(
                    next.formattedTime,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimary,
                      fontFamily: 'IBMPlexSansArabic',
                    ),
                  ),
                  const Gap(3),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 10,
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                  ),
                ],
              ),
              ),
            ],
          ),
      );
    });
  }

  Widget _buildDropdownDeedItem({
    required DailyDeedItem deed,
    required int index,
    required bool isLast,
    required ColorScheme colorScheme,
    required bool isDark,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 2 : 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: deed.route != null ? () => Get.toNamed(deed.route!) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(top: 1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withAlpha(isDark ? 45 : 24),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimary,
                  fontFamily: 'IBMPlexSansArabic',
                ),
              ),
            ),
            const Gap(8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deed.title,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      fontFamily: 'IBMPlexSansArabic',
                    ),
                  ),
                  if (deed.description != null &&
                      deed.description!.isNotEmpty) ...[
                    const Gap(2),
                    Text(
                      deed.description!,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.45,
                        color: isDark ? Colors.grey[400] : Colors.grey[700],
                        fontFamily: 'IBMPlexSansArabic',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
