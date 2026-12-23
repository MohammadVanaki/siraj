import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/routes/routes.dart';
import 'package:mawsueat/app/core/services/app_location_compass_service.dart';
import 'package:mawsueat/app/features/qibla/services/qibla_math_service.dart';

/// ویجت قبله‌نمای مینیمال و زنده برای هدر صفحه اصلی
class HomeMiniQiblaWidget extends StatelessWidget {
  const HomeMiniQiblaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final compassService = AppLocationCompassService.to;

    return Obx(() {
      final pos = compassService.currentPosition.value;
      final hasCompass = compassService.isCompassAvailable.value;
      final heading = compassService.smoothedHeading.value;

      final bool isLive = pos != null && hasCompass;
      double angleDiff = 0.0;
      bool isAligned = false;

      if (isLive) {
        final qiblaBearing = QiblaMathService.calculateQiblaBearing(
          pos.latitude,
          pos.longitude,
        );
        angleDiff = QiblaMathService.getAngleDifference(qiblaBearing, heading);
        isAligned = angleDiff.abs() <= 4.0;
      }

      final Color accentColor = isAligned
          ? const Color(0xFF10B981)
          : colorScheme.onPrimary;

      final Color bgColor = isAligned
          ? const Color(0xFF10B981).withAlpha(isDark ? 45 : 30)
          : (isDark
                ? Colors.white.withAlpha(20)
                : colorScheme.onPrimary.withAlpha(20));

      return Tooltip(
        message: 'القبلة',
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Get.toNamed(Routes.qibla),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 36,
              height: 36,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: isAligned
                    ? Border.all(
                        color: const Color(0xFF10B981).withAlpha(140),
                        width: 1,
                      )
                    : null,
              ),
              child: isLive
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(22, 22),
                          painter: _MiniDialPainter(
                            ringColor: accentColor.withAlpha(110),
                          ),
                        ),
                        Transform.rotate(
                          angle: angleDiff * math.pi / 180.0,
                          child: CustomPaint(
                            size: const Size(14, 14),
                            painter: _MiniNeedlePainter(
                              needleColor: accentColor,
                              tailColor: accentColor.withAlpha(75),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0.5,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Color(0xFF111111),
                                  Color(0xFF5C430A),
                                  Color(0xFFFFD54F),
                                ],
                                stops: [0.0, 0.52, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: SvgPicture.asset(
                        'assets/svgs/qibla-compass.svg',
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(
                          colorScheme.onPrimary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      );
    });
  }
}

class _MiniDialPainter extends CustomPainter {
  final Color ringColor;

  const _MiniDialPainter({required this.ringColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1;

    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _MiniDialPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor;
  }
}

class _MiniNeedlePainter extends CustomPainter {
  final Color needleColor;
  final Color tailColor;

  const _MiniNeedlePainter({
    required this.needleColor,
    required this.tailColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // نیمه بالایی عقربه (به سمت قبله)
    final tipPath = Path()
      ..moveTo(cx, 1.0)
      ..lineTo(cx + 3.0, cy)
      ..lineTo(cx - 3.0, cy)
      ..close();

    canvas.drawPath(
      tipPath,
      Paint()
        ..color = needleColor
        ..style = PaintingStyle.fill,
    );

    // نیمه پایینی عقربه
    final tailPath = Path()
      ..moveTo(cx, size.height - 1.5)
      ..lineTo(cx + 2.4, cy)
      ..lineTo(cx - 2.4, cy)
      ..close();

    canvas.drawPath(
      tailPath,
      Paint()
        ..color = tailColor
        ..style = PaintingStyle.fill,
    );

    // نقطه مرکزی
    canvas.drawCircle(
      Offset(cx, cy),
      1.6,
      Paint()
        ..color = needleColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniNeedlePainter oldDelegate) {
    return oldDelegate.needleColor != needleColor ||
        oldDelegate.tailColor != tailColor;
  }
}
