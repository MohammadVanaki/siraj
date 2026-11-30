import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mawsueat/app/core/utils/share_helper.dart';

void shareApp(BuildContext context) {
  final String appLink = Platform.isAndroid
      ? 'https://play.google.com/store/apps/details?id=com.dijlah.alseraj'
      : 'https://apps.apple.com/us/app/السـراج/id6833425251';

  ShareHelper.shareText(
    appLink,
    subject: 'أدعوك للاطلاع على هذا التطبيق',
    context: context,
  );
}
