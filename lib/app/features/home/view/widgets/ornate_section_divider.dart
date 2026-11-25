import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// ویجت اختصاصی جداکننده و کتیبه بخش‌های صفحه هوم (طرح کپسولی شیک با خطوط ظریف و مینیمال)
class OrnateSectionDivider extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? trailing;
  final Color? tintColor;
  final VoidCallback? onTap;

  const OrnateSectionDivider({
    super.key,
    required this.title,
    this.icon = Icons.music_note_rounded,
    this.trailing,
    this.tintColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // رنگ تم دینامیک برنامه (بر اساس پالت رنگ انتخابی کاربر)
    final brandColor = tintColor ?? colorScheme.onPrimary;

    // رنگ پس‌زمینه کپسول میانی
    final capsuleBg = isDark
        ? const Color(0xFF1E211E)
        : const Color(0xFFFDFBF7);

    final capsuleBorder = brandColor.withAlpha(isDark ? 100 : 70);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          // عرض کپسول میانی با توجه به عرض صفحه‌نمایش
          final capsuleWidth = math.min(totalWidth * 0.82, 310.0);
          const capsuleHeight = 48.0;
          const borderWidth = 1.1;

          return SizedBox(
            width: totalWidth,
            height: 52,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // ۱. خطوط جداکننده افقی و ظریف در دو سمت کتیبه (بدون هاله‌های کدر و شلوغ)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CleanDividerLinesPainter(
                      color: brandColor,
                      capsuleWidth: capsuleWidth,
                      isDark: isDark,
                    ),
                  ),
                ),

                // ۲. کتیبه کپسولی میانی (Center Stadium Capsule)
                Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(capsuleHeight / 2),
                      child: SizedBox(
                        width: capsuleWidth,
                        height: capsuleHeight,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // ۱. پس‌زمینه و کادر کلی کپسول با سایه نرم و بدون هاله رنگی
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: capsuleBg,
                                  borderRadius:
                                      BorderRadius.circular(capsuleHeight / 2),
                                  border: Border.all(
                                    color: capsuleBorder,
                                    width: borderWidth,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(isDark ? 45 : 10),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // ۲. نشان دایره‌ای آیکون: کاملاً مماس و فیکس روی لبه راست بدون هاله
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: capsuleHeight,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? const Color(0xFF282B28)
                                      : Colors.white,
                                  border: Border.all(
                                    color: brandColor.withAlpha(isDark ? 140 : 100),
                                    width: 1.1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(isDark ? 30 : 8),
                                      blurRadius: 3,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    icon,
                                    size: 22,
                                    color: brandColor,
                                  ),
                                ),
                              ),
                            ),

                            // ۳. دکمه یا بج انتخابی در سمت چپ
                            if (trailing != null)
                              Positioned(
                                left: 10,
                                child: trailing!,
                              ),

                            // ۴. متن عنوان کتیبه (کاملاً متقارن و در مرکز کتیبه)
                            Positioned(
                              left: trailing != null ? 76.0 : capsuleHeight,
                              right: capsuleHeight,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'IBMPlexSansArabic',
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1E211E),
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// نقاش خطوط جداکننده تمیز، ظریف و استاندارد با محوشدگی نرم در کناره‌ها
class _CleanDividerLinesPainter extends CustomPainter {
  final Color color;
  final double capsuleWidth;
  final bool isDark;

  const _CleanDividerLinesPainter({
    required this.color,
    required this.capsuleWidth,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final centerY = size.height / 2;
    final centerX = size.width / 2;
    final capsuleHalf = capsuleWidth / 2;

    final leftEnd = centerX - capsuleHalf - 6;
    final rightStart = centerX + capsuleHalf + 6;

    const marginX = 16.0;

    // خط سمت چپ
    if (leftEnd > marginX) {
      _drawLine(
        canvas: canvas,
        startX: marginX,
        endX: leftEnd,
        centerY: centerY,
        isLeft: true,
      );
    }

    // خط سمت راست
    if (size.width - marginX > rightStart) {
      _drawLine(
        canvas: canvas,
        startX: rightStart,
        endX: size.width - marginX,
        centerY: centerY,
        isLeft: false,
      );
    }
  }

  void _drawLine({
    required Canvas canvas,
    required double startX,
    required double endX,
    required double centerY,
    required bool isLeft,
  }) {
    // گرادینت خطی نرم: در لبه‌های بیرونی محو شده و نزدیک کتیبه شفافیت ملایم دارد
    final lineShader = ui.Gradient.linear(
      Offset(isLeft ? startX : endX, centerY),
      Offset(isLeft ? endX : startX, centerY),
      [
        color.withAlpha(0),
        color.withAlpha(isDark ? 70 : 50),
        color.withAlpha(isDark ? 140 : 110),
      ],
      const [0.0, 0.45, 1.0],
    );

    final linePaint = Paint()
      ..shader = lineShader
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(startX, centerY),
      Offset(endX, centerY),
      linePaint,
    );

    // نگین لوزی کوچک و ظریف متصل به خط در نزدیکی کتیبه
    final nodeX = isLeft ? endX - 3.5 : startX + 3.5;
    final diamondPaint = Paint()
      ..color = color.withAlpha(isDark ? 150 : 120)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(nodeX, centerY - 2.2);
    path.lineTo(nodeX + 2.2, centerY);
    path.lineTo(nodeX, centerY + 2.2);
    path.lineTo(nodeX - 2.2, centerY);
    path.close();
    canvas.drawPath(path, diamondPaint);
  }

  @override
  bool shouldRepaint(covariant _CleanDividerLinesPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.capsuleWidth != capsuleWidth ||
        oldDelegate.isDark != isDark;
  }
}
