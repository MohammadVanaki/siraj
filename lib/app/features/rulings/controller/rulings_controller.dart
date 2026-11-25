import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/features/rulings/data/models/marja_model.dart';
import 'package:mawsueat/app/features/rulings/data/models/ruling_category_model.dart';
import 'package:mawsueat/app/features/rulings/data/models/ruling_model.dart';
import 'package:mawsueat/app/features/rulings/data/repositories/rulings_repository.dart';
import 'package:share_plus/share_plus.dart';

class RulingsController extends GetxController {
  final RulingsRepository _repository;
  RulingsController(this._repository);

  // States
  final maraji = <MarjaModel>[].obs;
  final selectedMarjaId = 0.obs;

  final categories = <RulingCategoryModel>[].obs;
  final selectedCategoryId = 0.obs;

  final rulings = <RulingModel>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;

  final isSearching = false.obs;
  final searchQuery = ''.obs;
  final searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      final futures = await Future.wait([
        _repository.getMaraji(),
        _repository.getCategories(),
      ]);
      maraji.assignAll(futures[0] as List<MarjaModel>);
      categories.assignAll(futures[1] as List<RulingCategoryModel>);

      await fetchRulings();
    } catch (e) {
      debugPrint('Error loading rulings data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchRulings() async {
    isLoading.value = true;
    try {
      final result = await _repository.getRulings(
        marjaId: selectedMarjaId.value,
        categoryId: selectedCategoryId.value,
        searchQuery: searchQuery.value,
      );
      rulings.assignAll(result);
    } catch (e) {
      debugPrint('Error fetching rulings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectMarja(int id) {
    if (selectedMarjaId.value == id) return;
    selectedMarjaId.value = id;
    fetchRulings();
  }

  void selectCategory(int id) {
    if (selectedCategoryId.value == id) return;
    selectedCategoryId.value = id;
    fetchRulings();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    fetchRulings();
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      searchTextController.clear();
      searchQuery.value = '';
      fetchRulings();
    }
  }

  Future<void> toggleBookmark(RulingModel item) async {
    final index = rulings.indexWhere((element) => element.id == item.id);
    if (index == -1) return;

    final currentFav = item.isFavorite;
    rulings[index] = item.copyWith(isFavorite: !currentFav);
    HapticFeedback.lightImpact();

    try {
      final serverFav = await _repository.toggleBookmark(item.id);
      if (rulings[index].isFavorite != serverFav) {
        rulings[index] = rulings[index].copyWith(isFavorite: serverFav);
      }
    } catch (e) {
      rulings[index] = item;
    }
  }

  Future<bool> sendQuestion({
    required int marjaId,
    required int categoryId,
    required String question,
    String? contact,
  }) async {
    isSubmitting.value = true;
    try {
      final success = await _repository.submitQuestion(
        marjaId: marjaId,
        categoryId: categoryId,
        question: question,
        contactInfo: contact,
      );
      return success;
    } catch (e) {
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void copyRuling(RulingModel ruling, {BuildContext? context}) {
    final text = '''
📌 ${ruling.title}
🏛️ المرجع: ${ruling.marjaName}
📂 الباب: ${ruling.categoryTitle}

❓ السؤال:
${ruling.question}

💬 الجواب:
${ruling.answer}

تطبيق السراج - الاستفتاءات الشرعية
''';
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.mediumImpact();

    final targetContext = context ?? Get.context;
    if (targetContext != null) {
      try {
        final messenger = ScaffoldMessenger.of(targetContext);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF1E8267),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            duration: const Duration(seconds: 2),
            content: const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تم نسخ نص المسألة والجواب بنجاح',
                    style: TextStyle(
                      fontFamily: 'IBMPlexSansArabic',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      } catch (_) {}
    }

    Get.rawSnackbar(
      messageText: const Text(
        'تم نسخ نص المسألة والجواب بنجاح',
        style: TextStyle(
          fontFamily: 'IBMPlexSansArabic',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      icon: const Icon(
        Icons.check_circle_rounded,
        color: Colors.white,
        size: 20,
      ),
      backgroundColor: const Color(0xFF1E8267),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void shareRuling(RulingModel ruling, {BuildContext? context}) {
    final text = '''
📖 استفتاء شرعي (تطبيق السراج)
━━━━━━━━━━━━━━━━━━━━
📌 ${ruling.title}
🏛️ المرجع: ${ruling.marjaName} (${ruling.categoryTitle})

❓ السؤال:
${ruling.question}

💬 الفتوى والجواب:
${ruling.answer}
''';

    Rect? origin;
    try {
      final targetContext = context ?? Get.context;
      if (targetContext != null) {
        final box = targetContext.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          origin = box.localToGlobal(Offset.zero) & box.size;
        } else {
          final size = MediaQuery.of(targetContext).size;
          origin = Rect.fromLTWH(0, 0, size.width, size.height / 2);
        }
      }
    } catch (_) {}

    SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: ruling.title,
        sharePositionOrigin: origin,
      ),
    );
  }
}
