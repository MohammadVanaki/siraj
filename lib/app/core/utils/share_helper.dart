import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  /// اشتراک‌گذاری امن متن در اندروید و iOS (با محاسبه خودکار sharePositionOrigin برای آیفون و آیپد)
  static Future<void> shareText(
    String text, {
    String? subject,
    BuildContext? context,
  }) async {
    Rect? origin;
    try {
      final BuildContext? targetContext =
          (context != null && context.mounted) ? context : Get.context;
      if (targetContext != null) {
        final RenderObject? renderObject = targetContext.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          origin = renderObject.localToGlobal(Offset.zero) & renderObject.size;
        } else {
          final size = MediaQuery.of(targetContext).size;
          origin = Rect.fromLTWH(0, 0, size.width, size.height / 2);
        }
      }
    } catch (_) {}

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
  }
}
