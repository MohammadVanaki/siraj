import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';
import '../../model/note_model.dart';
import 'note_formatters.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onTogglePin,
    required this.onToggleComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = scheme.onPrimary;
    final accent = NotePalette.accentFor(note.colorIndex, brandColor);

    final cardBg = isDark ? Colors.white.withAlpha(10) : Colors.white;
    final borderColor = note.isPinned
        ? accent.withAlpha(isDark ? 120 : 110)
        : (isDark ? Colors.white.withAlpha(16) : Colors.grey.withAlpha(38));

    return ZoomTapAnimation(
      onTap: onTap,
      begin: 1.0,
      end: 0.985,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: note.isPinned ? 1.3 : 1,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: category + reminder + actions
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 32 : 20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(note.category.icon, size: 14, color: accent),
                      const Gap(5),
                      Text(
                        note.category.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (note.hasReminder && note.reminderAt != null) ...[
                  _ReminderBadge(note: note, accent: accent, isDark: isDark),
                  const Gap(4),
                ],
                _IconActionButton(
                  tooltip: note.isPinned ? 'إلغاء التثبيت' : 'تثبيت',
                  icon: note.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: note.isPinned
                      ? accent
                      : scheme.onSurface.withAlpha(130),
                  onTap: onTogglePin,
                ),
                _IconActionButton(
                  tooltip: 'حذف',
                  icon: Icons.delete_outline_rounded,
                  color: scheme.error.withAlpha(185),
                  onTap: onDelete,
                ),
              ],
            ),
            if (note.title.trim().isNotEmpty) ...[
              const Gap(10),
              Text(
                note.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: note.isCompleted
                      ? scheme.onSurface.withAlpha(115)
                      : scheme.onSurface,
                  decoration: note.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ],
            if (note.content.trim().isNotEmpty) ...[
              const Gap(5),
              Text(
                note.content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: note.isCompleted
                      ? scheme.onSurface.withAlpha(105)
                      : scheme.onSurface.withAlpha(195),
                  decoration: note.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ],
            const Gap(12),
            // Bottom row: completion toggle + date
            Row(
              children: [
                GestureDetector(
                  onTap: onToggleComplete,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: note.isCompleted
                          ? accent.withAlpha(isDark ? 35 : 22)
                          : (isDark
                                ? Colors.white.withAlpha(12)
                                : Colors.grey.withAlpha(22)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          note.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 15,
                          color: note.isCompleted
                              ? accent
                              : scheme.onSurface.withAlpha(150),
                        ),
                        const Gap(5),
                        Text(
                          note.isCompleted ? 'مكتملة' : 'تحديد كمكتمل',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: note.isCompleted
                                ? accent
                                : scheme.onSurface.withAlpha(170),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  formatArabicShortDate(note.updatedAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurface.withAlpha(120),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconActionButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: Icon(icon, size: 18, color: color),
    );
  }
}

class _ReminderBadge extends StatelessWidget {
  final NoteModel note;
  final Color accent;
  final bool isDark;

  const _ReminderBadge({
    required this.note,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = note.isReminderPast;
    final isDone = note.isCompleted;
    final Color badgeColor = isDone
        ? Colors.grey
        : (isPast ? Colors.orange.shade700 : accent);

    final dateText = formatArabicReminderDateTime(note.reminderAt!);
    final repeatSuffix = note.repeat != NoteRepeat.none
        ? ' (${note.repeat.label})'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(isDark ? 30 : 20),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPast ? Icons.notifications_off_outlined : Icons.alarm_rounded,
            size: 13,
            color: badgeColor,
          ),
          const Gap(4),
          Text(
            isPast ? 'منتهي' : '$dateText$repeatSuffix',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}
