import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/common/widgets/custom_app_bar.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';
import '../../controller/notes_controller.dart';
import '../../model/note_model.dart';
import '../widgets/note_card.dart';
import '../widgets/note_editor_sheet.dart';
import '../widgets/note_formatters.dart';

class NotesPage extends GetView<NotesController> {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = scheme.onPrimary;
    final fabFg = NotePalette.foregroundOn(brandColor, isDark);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: CustomAppBar(
        centerTitle: false,
        titleWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ملاحظاتي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            Text(
              'دوّن ملاحظاتك ومواعيدك مع تنبيهات ذكية',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          ZoomTapAnimation(
            onTap: () => NoteEditorSheet.show(context),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withAlpha(20)
                    : brandColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 19,
                color: brandColor,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary stats bar
          Obx(() {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Row(
                children: [
                  _StatPill(
                    label: 'الملاحظات',
                    value: controller.totalCount.toString(),
                    icon: Icons.note_alt_outlined,
                    brandColor: brandColor,
                    isDark: isDark,
                  ),
                  const Gap(8),
                  _StatPill(
                    label: 'تذكيرات نشطة',
                    value: controller.activeRemindersCount.toString(),
                    icon: Icons.alarm_on_rounded,
                    brandColor: brandColor,
                    isDark: isDark,
                  ),
                  const Gap(8),
                  _StatPill(
                    label: 'مكتملة',
                    value: controller.completedCount.toString(),
                    icon: Icons.check_circle_outline_rounded,
                    brandColor: brandColor,
                    isDark: isDark,
                  ),
                ],
              ),
            );
          }),

          // Search box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => controller.searchQuery.value = v,
              decoration: InputDecoration(
                hintText: 'ابحث في ملاحظاتك...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: scheme.onSurface.withAlpha(130),
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: brandColor,
                  size: 20,
                ),
                filled: true,
                fillColor: isDark ? Colors.white.withAlpha(10) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark
                        ? Colors.white.withAlpha(16)
                        : Colors.grey.withAlpha(38),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: brandColor, width: 1.3),
                ),
              ),
            ),
          ),
          const Gap(10),

          // Main filter & category chips
          Obx(() {
            return SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ...NoteFilter.values.map((filter) {
                    final selected = controller.selectedFilter.value == filter;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _FilterPill(
                        label: filter.label,
                        selected: selected,
                        brandColor: brandColor,
                        isDark: isDark,
                        onTap: () => controller.selectedFilter.value = filter,
                      ),
                    );
                  }),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    color: scheme.onSurface.withAlpha(30),
                  ),
                  ...NoteCategory.values.map((cat) {
                    final selected = controller.selectedCategory.value == cat;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _FilterPill(
                        label: cat.label,
                        icon: cat.icon,
                        selected: selected,
                        brandColor: brandColor,
                        isDark: isDark,
                        onTap: () {
                          controller.selectedCategory.value = selected
                              ? null
                              : cat;
                        },
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const Gap(10),

          // Notes list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = controller.filteredNotes;
              if (items.isEmpty) {
                return _EmptyNotesView(
                  hasAnyNotes: controller.notes.isNotEmpty,
                  brandColor: brandColor,
                  fabFg: fabFg,
                  onAddPressed: () => NoteEditorSheet.show(context),
                );
              }

              return ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Gap(10),
                itemBuilder: (context, index) {
                  final note = items[index];
                  return NoteCard(
                    note: note,
                    onTap: () => NoteEditorSheet.show(context, existing: note),
                    onTogglePin: () => controller.togglePin(note),
                    onToggleComplete: () => controller.toggleCompleted(note),
                    onDelete: () => _confirmDelete(context, note),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandColor,
        foregroundColor: fabFg,
        elevation: 2,
        onPressed: () => NoteEditorSheet.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'ملاحظة جديدة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, NoteModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الملاحظة'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذه الملاحظة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'حذف',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteNote(note);
    }
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color brandColor;
  final bool isDark;

  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withAlpha(10) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(16)
                : brandColor.withAlpha(32),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: brandColor.withAlpha(isDark ? 28 : 20),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 15, color: brandColor),
            ),
            const Gap(7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: scheme.onSurface.withAlpha(155),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    this.icon,
    required this.selected,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? brandColor.withAlpha(isDark ? 42 : 24)
              : (isDark ? Colors.white.withAlpha(10) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? brandColor.withAlpha(130)
                : (isDark
                      ? Colors.white.withAlpha(16)
                      : Colors.grey.withAlpha(38)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? brandColor
                    : scheme.onSurface.withAlpha(155),
              ),
              const Gap(5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected
                    ? brandColor
                    : scheme.onSurface.withAlpha(190),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotesView extends StatelessWidget {
  final bool hasAnyNotes;
  final Color brandColor;
  final Color fabFg;
  final VoidCallback onAddPressed;

  const _EmptyNotesView({
    required this.hasAnyNotes,
    required this.brandColor,
    required this.fabFg,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: brandColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.edit_note_rounded,
                size: 46,
                color: brandColor,
              ),
            ),
            const Gap(14),
            Text(
              hasAnyNotes
                  ? 'لا توجد ملاحظات مطابقة للبحث'
                  : 'لا توجد ملاحظات بعد',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Gap(6),
            Text(
              hasAnyNotes
                  ? 'جرّب تغيير كلمات البحث أو التصنيف المختار'
                  : 'أضف ملاحظتك الأولى مع تذكير في الوقت الذي يناسبك\n(مثال: زيارة الحرم غداً الساعة 5 عصراً)',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: scheme.onSurface.withAlpha(160),
              ),
            ),
            if (!hasAnyNotes) ...[
              const Gap(18),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  foregroundColor: fabFg,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onAddPressed,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'إضافة ملاحظة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
