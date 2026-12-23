import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../controller/notes_controller.dart';
import '../../model/note_model.dart';
import '../../service/notes_reminder_service.dart';
import 'note_formatters.dart';

class NoteEditorSheet extends StatefulWidget {
  final NoteModel? existing;

  const NoteEditorSheet({super.key, this.existing});

  static Future<void> show(BuildContext context, {NoteModel? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteEditorSheet(existing: existing),
    );
  }

  @override
  State<NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<NoteEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late NoteCategory _category;
  late int _colorIndex;
  late bool _isPinned;
  late bool _hasReminder;
  late DateTime _reminderAt;
  late NoteRepeat _repeat;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _contentController = TextEditingController(text: existing?.content ?? '');
    _category = existing?.category ?? NoteCategory.general;
    _colorIndex = existing?.colorIndex ?? 0;
    _isPinned = existing?.isPinned ?? false;
    _hasReminder = existing?.hasReminder ?? false;
    _reminderAt =
        existing?.reminderAt ??
        DateTime.now().add(const Duration(hours: 1)).copyWith(second: 0);
    _repeat = existing?.repeat ?? NoteRepeat.none;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _applyPreset(DateTime target) {
    setState(() {
      _hasReminder = true;
      _reminderAt = target;
    });
  }

  DateTime _nextFridayNight() {
    final now = DateTime.now();
    int daysUntilThursday = (DateTime.thursday - now.weekday + 7) % 7;
    var candidate = DateTime(
      now.year,
      now.month,
      now.day + daysUntilThursday,
      20,
      0,
    );
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderAt.isBefore(now) ? now : _reminderAt,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() {
      _reminderAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _reminderAt.hour,
        _reminderAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_reminderAt),
    );
    if (picked == null) return;
    setState(() {
      _reminderAt = DateTime(
        _reminderAt.year,
        _reminderAt.month,
        _reminderAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      _showSnack('يرجى كتابة عنوان أو نص الملاحظة أولاً');
      return;
    }

    if (_hasReminder &&
        _repeat == NoteRepeat.none &&
        _reminderAt.isBefore(DateTime.now())) {
      _showSnack('وقت التذكير المحدد قد مضى، يرجى اختيار وقت قادم');
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _isSaving = true);
    try {
      final controller = Get.find<NotesController>();
      await controller.saveNote(
        existing: widget.existing,
        title: title,
        content: content,
        category: _category,
        colorIndex: _colorIndex,
        isPinned: _isPinned,
        hasReminder: _hasReminder,
        reminderAt: _hasReminder ? _reminderAt : null,
        repeat: _repeat,
      );
      if (mounted) {
        Navigator.of(context).pop();
        if (_hasReminder) {
          messenger?.hideCurrentSnackBar();
          messenger?.showSnackBar(
            SnackBar(
              content: Text(
                'تم جدولة التذكير: ${formatArabicReminderDateTime(_reminderAt)}',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = scheme.onPrimary;
    final accent = NotePalette.accentFor(_colorIndex, brandColor);
    final buttonFg = NotePalette.foregroundOn(accent, isDark);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final fieldFill = isDark ? Colors.white.withAlpha(10) : Colors.white;
    final fieldBorder = isDark
        ? Colors.white.withAlpha(20)
        : Colors.grey.withAlpha(45);

    final now = DateTime.now();
    final todayEvening = DateTime(now.year, now.month, now.day, 20, 0);
    final tomorrowMorning = DateTime(now.year, now.month, now.day + 1, 8, 0);
    final tomorrowAsr = DateTime(now.year, now.month, now.day + 1, 17, 0);

    final maxHeight = MediaQuery.of(context).size.height * 0.86;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fixed top drag handle + header (allows smooth drag-to-dismiss)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withAlpha(65),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const Gap(12),
                Row(
                  children: [
                    Text(
                      widget.existing == null
                          ? 'ملاحظة جديدة'
                          : 'تعديل الملاحظة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    _SelectablePill(
                      label: 'تثبيت',
                      icon: _isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      selected: _isPinned,
                      accent: accent,
                      isDark: isDark,
                      onTap: () => setState(() => _isPinned = !_isPinned),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'العنوان (اختياري)',
                hintText: 'مثال: زيارة الحرم الشريف',
                filled: true,
                fillColor: fieldFill,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: accent, width: 1.4),
                ),
              ),
            ),
            const Gap(10),
            TextField(
              controller: _contentController,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: 'نص الملاحظة',
                hintText: 'مثال: الذهاب إلى الحرم غداً الساعة 5 عصراً',
                alignLabelWithHint: true,
                filled: true,
                fillColor: fieldFill,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: accent, width: 1.4),
                ),
              ),
            ),
            const Gap(16),
            Text(
              'التصنيف',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: scheme.onSurface,
              ),
            ),
            const Gap(8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: NoteCategory.values.map((cat) {
                return _SelectablePill(
                  label: cat.label,
                  icon: cat.icon,
                  selected: _category == cat,
                  accent: accent,
                  isDark: isDark,
                  onTap: () => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const Gap(16),
            Text(
              'لون التمييز',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: scheme.onSurface,
              ),
            ),
            const Gap(8),
            Row(
              children: List.generate(NotePalette.accents.length, (index) {
                final c = NotePalette.accentFor(index, brandColor);
                final selected = _colorIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _colorIndex = index),
                  child: Container(
                    width: 30,
                    height: 30,
                    margin: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: scheme.onSurface, width: 2.2)
                          : Border.all(
                              color: scheme.onSurface.withAlpha(40),
                              width: 1,
                            ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            size: 16,
                            color: NotePalette.foregroundOn(c, isDark),
                          )
                        : null,
                  ),
                );
              }),
            ),
            const Gap(16),
            // Reminder section
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withAlpha(10) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _hasReminder
                      ? accent.withAlpha(110)
                      : (isDark
                            ? Colors.white.withAlpha(16)
                            : Colors.grey.withAlpha(40)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(isDark ? 32 : 20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const Gap(10),
                      const Expanded(
                        child: Text(
                          'تفعيل التذكير (إشعار)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Switch(
                        value: _hasReminder,
                        activeThumbColor: NotePalette.foregroundOn(
                          accent,
                          isDark,
                        ),
                        activeTrackColor: accent,
                        inactiveThumbColor: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade600,
                        inactiveTrackColor: isDark
                            ? Colors.white.withAlpha(25)
                            : Colors.grey.shade300,
                        trackOutlineColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                        onChanged: (v) => setState(() => _hasReminder = v),
                      ),
                    ],
                  ),
                  if (_hasReminder) ...[
                    const Gap(10),
                    Text(
                      'اختيار سريع:',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withAlpha(170),
                      ),
                    ),
                    const Gap(8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _QuickPresetChip(
                          label: 'بعد ساعة',
                          accent: accent,
                          isDark: isDark,
                          onTap: () => _applyPreset(
                            DateTime.now().add(const Duration(hours: 1)),
                          ),
                        ),
                        if (todayEvening.isAfter(now))
                          _QuickPresetChip(
                            label: 'اليوم 8:00 م',
                            accent: accent,
                            isDark: isDark,
                            onTap: () => _applyPreset(todayEvening),
                          ),
                        _QuickPresetChip(
                          label: 'غداً 8:00 ص',
                          accent: accent,
                          isDark: isDark,
                          onTap: () => _applyPreset(tomorrowMorning),
                        ),
                        _QuickPresetChip(
                          label: 'غداً 5:00 م',
                          accent: accent,
                          isDark: isDark,
                          onTap: () => _applyPreset(tomorrowAsr),
                        ),
                        _QuickPresetChip(
                          label: 'ليلة الجمعة',
                          accent: accent,
                          isDark: isDark,
                          onTap: () => _applyPreset(_nextFridayNight()),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onSurface,
                              side: BorderSide(color: fieldBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _pickDate,
                            icon: Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: accent,
                            ),
                            label: Text(
                              formatArabicShortDate(_reminderAt),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                        const Gap(8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onSurface,
                              side: BorderSide(color: fieldBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _pickTime,
                            icon: Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: accent,
                            ),
                            label: Text(
                              formatArabicTime(_reminderAt),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        const Text(
                          'التكرار:',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(10),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            children: NoteRepeat.values.map((mode) {
                              return _SelectablePill(
                                label: mode.label,
                                selected: _repeat == mode,
                                accent: accent,
                                isDark: isDark,
                                onTap: () => setState(() => _repeat = mode),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: accent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        onPressed: () async {
                          await NotesReminderService.showTestNotification();
                          if (mounted) {
                            _showSnack('تم إرسال إشعار تجريبي');
                          }
                        },
                        icon: const Icon(
                          Icons.notifications_outlined,
                          size: 16,
                        ),
                        label: const Text(
                          'تجربة التنبيه الآن',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: buttonFg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: buttonFg,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  widget.existing == null ? 'حفظ الملاحظة' : 'تحديث الملاحظة',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  const _SelectablePill({
    required this.label,
    this.icon,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? accent.withAlpha(isDark ? 42 : 24)
              : (isDark ? Colors.white.withAlpha(10) : Colors.grey.withAlpha(18)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? accent.withAlpha(130)
                : (isDark ? Colors.white.withAlpha(16) : Colors.grey.withAlpha(35)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected ? accent : scheme.onSurface.withAlpha(160),
              ),
              const Gap(5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? accent : scheme.onSurface.withAlpha(200),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPresetChip extends StatelessWidget {
  final String label;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickPresetChip({
    required this.label,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accent.withAlpha(isDark ? 28 : 16),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withAlpha(50)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
      ),
    );
  }
}
