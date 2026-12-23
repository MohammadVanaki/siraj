import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/common/widgets/custom_app_bar.dart';
import '../../controller/salati_controller.dart';
import '../../model/fiqh_ruling_item.dart';

class SalatiFiqhPage extends GetView<SalatiController> {
  const SalatiFiqhPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final brandColor = scheme.onPrimary;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: CustomAppBar(
        centerTitle: false,
        titleWidget: Text(
          'الأحكام الشرعية والمرجع',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: scheme.onSurface,
          ),
        ),
      ),
      body: Obx(() {
        final selectedMarja = controller.selectedMarja;
        final rulings = controller.rulingsForSelectedMarja;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            const Text(
              'اختيار مرجع التقليد (الفقه الإمامي الاثنا عشري)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const Gap(8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SalatiFiqhCatalog.maraji.map((marja) {
                final isSelected = marja.id == selectedMarja.id;
                return ChoiceChip(
                  label: Text(
                    marja.name,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? brandColor : scheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: brandColor.withAlpha(isDark ? 42 : 24),
                  backgroundColor:
                      isDark ? Colors.white.withAlpha(10) : Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? brandColor.withAlpha(130)
                        : (isDark
                              ? Colors.white.withAlpha(16)
                              : Colors.grey.withAlpha(38)),
                  ),
                  checkmarkColor: brandColor,
                  onSelected: (_) => controller.setMarja(marja.id),
                );
              }).toList(),
            ),
            const Gap(18),
            Text(
              'أحكام القضاء وفق فتاوى ${selectedMarja.name}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const Gap(10),
            ...rulings.map(
              (ruling) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withAlpha(10) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withAlpha(16)
                        : Colors.grey.withAlpha(38),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.onPrimary.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ruling.category.arabicTitle,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      ruling.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      ruling.summary,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: scheme.onSurface.withAlpha(210),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'المصدر: ${ruling.sourceReference}',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurface.withAlpha(140),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
