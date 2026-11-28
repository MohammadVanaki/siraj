import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

void shareApp(BuildContext context) {
  String appLink = Platform.isAndroid
      ? 'https://play.google.com/store/apps/details?id=com.dijlah.alseraj'
      : 'https://apps.apple.com/us/app/السـراج/id6833425251';

  try {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final Rect? origin = (box != null && box.hasSize)
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    Share.share(
      appLink,
      subject: 'أدعوك للاطلاع على هذا التطبيق',
      sharePositionOrigin: origin,
    );
  } catch (_) {
    Share.share(
      appLink,
      subject: 'أدعوك للاطلاع على هذا التطبيق',
    );
  }
}
