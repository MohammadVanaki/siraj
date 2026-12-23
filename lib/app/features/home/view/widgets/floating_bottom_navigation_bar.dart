import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/routes/routes.dart';
import 'package:mawsueat/app/features/home/view/controller/bottom_navigation_controller.dart';
import 'package:mawsueat/app/features/home/view/controller/home_audio_player_controller.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class FloatingBottomNavigationBar extends StatelessWidget {
  const FloatingBottomNavigationBar({
    super.key,
    required this.controller,
  });

  final BottomNavigationController controller;

  static const Duration _morphDuration = Duration(milliseconds: 320);
  static const Curve _morphCurve = Curves.easeOutCubic;

  static const double _circleSize = 60.0;
  static const double _navHeight = 60.0;
  static const double _playerExpandedHeight = 64.0;
  static const double _gap = 10.0;

  static const List<Map<String, String>> _navItems = [
    {
      'title': 'الرئيسية',
      'activeIcon': 'assets/svgs/fill/house-chimney.svg',
      'inactiveIcon': 'assets/svgs/house.svg',
    },
    {
      'title': 'حول التطبيق',
      'activeIcon': 'assets/svgs/fill/info.svg',
      'inactiveIcon': 'assets/svgs/info.svg',
    },
    {
      'title': 'الإعدادات',
      'activeIcon': 'assets/svgs/fill/settings.svg',
      'inactiveIcon': 'assets/svgs/settings.svg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = colorScheme.onPrimary;

    final audioController = Get.isRegistered<HomeAudioPlayerController>()
        ? HomeAudioPlayerController.to
        : Get.put(HomeAudioPlayerController());

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;

            return Obx(() {
              final isCollapsed = controller.isCollapsed.value;
              final selectedIndex = controller.selectedIndex.value;
              final totalHeight = isCollapsed
                  ? _navHeight
                  : _playerExpandedHeight + _gap + _navHeight;

              final navWidth = isCollapsed
                  ? _circleSize
                  : (maxWidth - _circleSize - _gap).clamp(160.0, maxWidth);

              return AnimatedContainer(
                duration: _morphDuration,
                curve: _morphCurve,
                height: totalHeight,
                width: maxWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Mini-Player Pill (top full-width when expanded, center-docked when collapsed)
                    AnimatedPositionedDirectional(
                      duration: _morphDuration,
                      curve: _morphCurve,
                      bottom: isCollapsed ? 0 : (_navHeight + _gap),
                      start: isCollapsed ? (_circleSize + _gap) : 0,
                      end: isCollapsed ? (_circleSize + _gap) : 0,
                      height: isCollapsed ? _navHeight : _playerExpandedHeight,
                      child: _FloatingMiniPlayer(
                        audioController: audioController,
                        isCollapsed: isCollapsed,
                        isDark: isDark,
                        brandColor: brandColor,
                        onSurface: colorScheme.onSurface,
                      ),
                    ),

                    // 2. Navigation Pill (full 3-tab pill when expanded, active-tab circle when collapsed)
                    AnimatedPositionedDirectional(
                      duration: _morphDuration,
                      curve: _morphCurve,
                      bottom: 0,
                      start: 0,
                      width: navWidth,
                      height: _navHeight,
                      child: _LiquidGlassSurface(
                        isDark: isDark,
                        brandColor: brandColor,
                        borderRadius: _navHeight / 2,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          child: isCollapsed
                              ? _CollapsedNavButton(
                                  key: ValueKey('collapsed_$selectedIndex'),
                                  iconPath: _navItems[selectedIndex]['activeIcon']!,
                                  brandColor: brandColor,
                                  isDark: isDark,
                                  onTap: () => controller.setCollapsed(false),
                                )
                              : _ExpandedNavTabs(
                                  key: const ValueKey('expanded_tabs'),
                                  items: _navItems,
                                  selectedIndex: selectedIndex,
                                  brandColor: brandColor,
                                  isDark: isDark,
                                  onSelect: controller.onItemTapped,
                                ),
                        ),
                      ),
                    ),

                    // 3. Detached Prayer Times Circle
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      width: _circleSize,
                      height: _circleSize,
                      child: ZoomTapAnimation(
                        onTap: () => Get.toNamed(Routes.prayerTimes),
                        child: _LiquidGlassSurface(
                          isDark: isDark,
                          brandColor: brandColor,
                          borderRadius: _circleSize / 2,
                          child: Center(
                            child: Icon(
                              Icons.mosque_rounded,
                              size: 24,
                              color: isDark
                                  ? Colors.white.withAlpha(235)
                                  : brandColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        ),
      ),
    );
  }
}

class _LiquidGlassSurface extends StatelessWidget {
  const _LiquidGlassSurface({
    required this.isDark,
    required this.brandColor,
    required this.borderRadius,
    required this.child,
  });

  final bool isDark;
  final Color brandColor;
  final double borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 110 : 28),
            blurRadius: 22,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        const Color(0xFF2D2B30).withAlpha(205),
                        const Color(0xFF19181C).withAlpha(225),
                      ]
                    : [
                        Colors.white.withAlpha(230),
                        Colors.white.withAlpha(195),
                      ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withAlpha(42)
                    : brandColor.withAlpha(38),
                width: 1.15,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CollapsedNavButton extends StatelessWidget {
  const _CollapsedNavButton({
    super.key,
    required this.iconPath,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  final String iconPath;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZoomTapAnimation(
      onTap: onTap,
      child: Center(
        child: SvgPicture.asset(
          iconPath,
          width: 22,
          height: 22,
          colorFilter: ColorFilter.mode(
            isDark ? Colors.white : brandColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

class _ExpandedNavTabs extends StatelessWidget {
  const _ExpandedNavTabs({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.brandColor,
    required this.isDark,
    required this.onSelect,
  });

  final List<Map<String, String>> items;
  final int selectedIndex;
  final Color brandColor;
  final bool isDark;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        children: List.generate(items.length, (index) {
          final isSelected = selectedIndex == index;
          final item = items[index];
          final activeColor = isDark ? Colors.white : brandColor;
          final inactiveColor = isDark
              ? Colors.white.withAlpha(165)
              : Colors.grey.shade700;

          return Expanded(
            child: ZoomTapAnimation(
              onTap: () => onSelect(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark
                          ? Colors.white.withAlpha(28)
                          : brandColor.withAlpha(24))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      isSelected ? item['activeIcon']! : item['inactiveIcon']!,
                      width: 19,
                      height: 19,
                      colorFilter: ColorFilter.mode(
                        isSelected ? activeColor : inactiveColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      item['title']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.1,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontFamily: 'IBMPlexSansArabic',
                        color: isSelected ? activeColor : inactiveColor,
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
  }
}

class _FloatingMiniPlayer extends StatelessWidget {
  const _FloatingMiniPlayer({
    required this.audioController,
    required this.isCollapsed,
    required this.isDark,
    required this.brandColor,
    required this.onSurface,
  });

  final HomeAudioPlayerController audioController;
  final bool isCollapsed;
  final bool isDark;
  final Color brandColor;
  final Color onSurface;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPlaying = audioController.isPlaying.value;
      final isLoading = audioController.isLoading.value;
      final title = audioController.title.value;
      final reciter = audioController.reciter.value;
      final position = audioController.position.value;
      final duration = audioController.duration.value;

      final progress = duration.inMilliseconds > 0
          ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
          : 0.0;

      final artSize = isCollapsed ? 38.0 : 44.0;
      final playButtonSize = isCollapsed ? 36.0 : 40.0;

      return _LiquidGlassSurface(
        isDark: isDark,
        brandColor: brandColor,
        borderRadius: isCollapsed ? 30 : 32,
        child: Stack(
          children: [
            // Subtle bottom progress line
            if (progress > 0)
              Positioned(
                left: 18,
                right: 18,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? Colors.white.withAlpha(180) : brandColor,
                    ),
                  ),
                ),
              ),

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCollapsed ? 9 : 12,
                vertical: 6,
              ),
              child: Row(
                children: [
                  // Cover Thumbnail (links to الأدعية والزيارات archive)
                  ZoomTapAnimation(
                    onTap: () => Get.toNamed(Routes.duasAndZiyarat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      width: artSize,
                      height: artSize,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          isCollapsed ? 12 : 14,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            brandColor,
                            brandColor.withAlpha(185),
                          ],
                        ),
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.headphones_rounded,
                        color: Colors.white,
                        size: isCollapsed ? 19 : 22,
                      ),
                    ),
                  ),

                  Gap(isCollapsed ? 8 : 11),

                  // Title & Reciter
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isCollapsed ? 12 : 13.5,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'IBMPlexSansArabic',
                            color: isDark ? Colors.white : onSurface,
                            height: 1.2,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          reciter,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isCollapsed ? 10 : 11,
                            fontFamily: 'IBMPlexSansArabic',
                            color: isDark
                                ? Colors.white.withAlpha(165)
                                : onSurface.withAlpha(160),
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Gap(isCollapsed ? 4 : 8),

                  // Play / Pause Circle Button
                  ZoomTapAnimation(
                    onTap: audioController.togglePlayPause,
                    child: Container(
                      width: playButtonSize,
                      height: playButtonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? Colors.white.withAlpha(24)
                            : brandColor.withAlpha(24),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withAlpha(45)
                              : brandColor.withAlpha(55),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: isLoading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDark ? Colors.white : brandColor,
                                  ),
                                ),
                              )
                            : Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: isCollapsed ? 22 : 24,
                                color: isDark ? Colors.white : brandColor,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
