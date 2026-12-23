import 'package:flutter/material.dart';

class NotePalette {
  /// Index 0 uses the active app theme's brandColor (colorScheme.onPrimary).
  /// Indices 1..5 are muted, harmonious accents that work in both light and dark modes.
  static const List<Color?> accents = [
    null, // Uses active theme brandColor
    Color(0xFF9A7B3E), // Warm Gold
    Color(0xFF2E6F6D), // Deep Teal
    Color(0xFF4A628A), // Slate Blue
    Color(0xFF5A7D5A), // Sage Green
    Color(0xFF8C5362), // Muted Rose
  ];

  static Color accentFor(int index, Color brandColor) {
    if (index <= 0 || index >= accents.length) return brandColor;
    return accents[index] ?? brandColor;
  }

  static Color foregroundOn(Color background, bool isDark) {
    if (background.computeLuminance() > 0.55) {
      return const Color(0xFF1A1717);
    }
    return isDark ? const Color(0xFF1A1717) : Colors.white;
  }
}

String formatArabicTime(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour < 12 ? 'ص' : 'م';
  return '$hour12:$minute $period';
}

String formatArabicReminderDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diffDays = target.difference(today).inDays;

  final timeStr = formatArabicTime(dt);
  if (diffDays == 0) {
    return 'اليوم $timeStr';
  } else if (diffDays == 1) {
    return 'غداً $timeStr';
  } else if (diffDays == -1) {
    return 'أمس $timeStr';
  }
  return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} • $timeStr';
}

String formatArabicShortDate(DateTime dt) {
  return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
}
