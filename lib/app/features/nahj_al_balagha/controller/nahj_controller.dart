import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/nahj_category_model.dart';
import '../data/models/nahj_entry_model.dart';
import '../data/repositories/nahj_repository.dart';

class NahjController extends GetxController {
  final NahjRepository repository;

  NahjController({required this.repository});

  final RxList<NahjCategoryModel> categories = <NahjCategoryModel>[].obs;
  final RxString selectedCategory = 'sermons'.obs;

  final RxList<NahjEntryModel> entries = <NahjEntryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt currentPage = 1.obs;
  final RxBool hasMore = false.obs;
  final RxInt totalCount = 0.obs;

  final RxString searchQuery = ''.obs;
  final RxBool showOnlyBookmarks = false.obs;
  final RxList<String> bookmarkedIds = <String>[].obs;
  final RxList<NahjEntryModel> bookmarkedEntries = <NahjEntryModel>[].obs;

  final ScrollController scrollController = ScrollController();
  Timer? _debounceTimer;
  final Map<String, List<NahjEntryModel>> _categorySearchCache = {};

  /// حذف اعراب، تشدید، تنوین و تطویل و یکسان‌سازی حروف عربی برای جستجوی دقیق بدون اعراب
  static String normalizeArabic(String text) {
    return text
        .replaceAll(
          RegExp(
            r'[\u064B-\u065F\u0670\u0640\u06D6-\u06ED\u200C\u200D\u200E\u200F\uFEFF]',
          ),
          '',
        )
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ئ', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ة', 'ه')
        .replaceAll('ک', 'ك')
        .replaceAll('ی', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }

  /// حذف اعراب و تبدیل حروف فارسی به عربی برای ارسال به API
  static String _stripDiacritics(String text) {
    return text
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'), '')
        .replaceAll('ک', 'ك')
        .replaceAll('ی', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static const List<NahjCategoryModel> defaultFallbackCategories = [
    NahjCategoryModel(slug: 'sermons', titleArabic: 'الخطب', count: 240),
    NahjCategoryModel(slug: 'letters', titleArabic: 'الرسائل', count: 79),
    NahjCategoryModel(slug: 'wisdom', titleArabic: 'الحكم', count: 470),
    NahjCategoryModel(slug: 'rare_words', titleArabic: 'غريب الكلام', count: 9),
  ];

  @override
  void onInit() {
    super.onInit();
    _loadBookmarks();
    _setupScrollListener();
    loadCategoriesAndInitialEntries();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    scrollController.dispose();
    super.onClose();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 250 &&
          !isLoading.value &&
          !isLoadingMore.value &&
          hasMore.value &&
          !showOnlyBookmarks.value) {
        loadMoreEntries();
      }
    });
  }

  void reloadBookmarks() {
    _loadBookmarks();
  }

  void _loadBookmarks() {
    bookmarkedIds.assignAll(repository.getBookmarkedIds());
    bookmarkedEntries.assignAll(repository.getBookmarkedEntries());

    final existingIds = bookmarkedEntries.map((e) => e.id).toSet();
    for (final id in bookmarkedIds) {
      if (!existingIds.contains(id)) {
        repository.getEntryDetail(id).then((entry) {
          if (entry != null && !bookmarkedEntries.any((e) => e.id == entry.id)) {
            bookmarkedEntries.add(entry);
          }
        }).catchError((_) {});
      }
    }
  }

  Future<void> loadCategoriesAndInitialEntries() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final cats = await repository.getCategories();
      if (cats.isNotEmpty) {
        categories.assignAll(cats);
      } else {
        categories.assignAll(defaultFallbackCategories);
      }

      if (!categories.any((c) => c.slug == selectedCategory.value)) {
        selectedCategory.value = categories.first.slug;
      }

      await fetchEntries(reset: true);
    } catch (e) {
      debugPrint('Error in loadCategoriesAndInitialEntries: $e');
      if (categories.isEmpty) {
        categories.assignAll(defaultFallbackCategories);
      }
      hasError.value = true;
      errorMessage.value = 'تعذر الاتصال بالخادم، يرجى المحاولة لاحقاً';
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(String slug) {
    if (showOnlyBookmarks.value) {
      showOnlyBookmarks.value = false;
    }
    if (selectedCategory.value == slug) return;
    selectedCategory.value = slug;
    fetchEntries(reset: true);
  }

  Future<void> fetchEntries({
    bool reset = true,
    bool forceRefresh = false,
  }) async {
    if (reset) {
      currentPage.value = 1;
      hasMore.value = false;
      entries.clear();
      isLoading.value = true;
    }

    try {
      hasError.value = false;
      final rawQuery = searchQuery.value.trim();
      final String? strippedQuery =
          rawQuery.isNotEmpty ? _stripDiacritics(rawQuery) : null;

      var result = await repository.getEntries(
        category: selectedCategory.value,
        page: currentPage.value,
        limit: 20,
        q: strippedQuery != null && strippedQuery.isNotEmpty
            ? strippedQuery
            : null,
      );

      List<NahjEntryModel> list =
          (result['entries'] as List<NahjEntryModel>?) ?? [];
      bool more = result['hasMore'] == true;
      int total = (result['total'] as int?) ?? list.length;

      // اگر جستجو در صفحه اول نتیجه‌ای نداد، با نرمال‌سازی الف/همزه/هاء یا جستجوی محلی بدون اعراب تلاش کن
      if (reset && strippedQuery != null && strippedQuery.isNotEmpty && list.isEmpty) {
        final alefNormalized = strippedQuery
            .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
            .replaceAll('ى', 'ي')
            .replaceAll('ة', 'ه');

        if (alefNormalized != strippedQuery) {
          result = await repository.getEntries(
            category: selectedCategory.value,
            page: 1,
            limit: 20,
            q: alefNormalized,
          );
          list = (result['entries'] as List<NahjEntryModel>?) ?? [];
          more = result['hasMore'] == true;
          total = (result['total'] as int?) ?? list.length;
        }

        if (list.isEmpty) {
          final normQ = normalizeArabic(rawQuery);
          final allCat = await _getAllCategoryEntries(selectedCategory.value);
          list = allCat.where((e) {
            final haystack = normalizeArabic(
              '${e.titleArabic} ${e.excerptArabic ?? ''} ${e.bodyArabic ?? ''}',
            );
            return haystack.contains(normQ);
          }).toList();
          more = false;
          total = list.length;
        }
      }

      if (reset) {
        entries.assignAll(list);
      } else {
        entries.addAll(list);
      }

      hasMore.value = more;
      totalCount.value = total;
    } catch (e) {
      debugPrint('Error fetching Nahj entries: $e');
      if (reset && entries.isEmpty) {
        hasError.value = true;
        errorMessage.value = 'حدث خطأ أثناء تحميل البيانات';
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreEntries() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    currentPage.value++;
    await fetchEntries(reset: false);
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      searchQuery.value = query;
      fetchEntries(reset: true);
    });
  }

  void clearSearch() {
    searchQuery.value = '';
    fetchEntries(reset: true);
  }

  void toggleBookmarksFilter() {
    showOnlyBookmarks.value = !showOnlyBookmarks.value;
  }

  bool isBookmarked(String entryId) => bookmarkedIds.contains(entryId);

  Future<void> toggleBookmark(dynamic entryOrId) async {
    await repository.toggleBookmark(entryOrId);
    _loadBookmarks();
  }

  Future<List<NahjEntryModel>> _getAllCategoryEntries(String category) async {
    if (_categorySearchCache.containsKey(category)) {
      return _categorySearchCache[category]!;
    }
    final List<NahjEntryModel> collected = [];
    try {
      int page = 1;
      bool hasMorePages = true;
      while (hasMorePages && page <= 10) {
        final res = await repository.remoteDataSource.getEntries(
          category: category,
          page: page,
          limit: 100,
        );
        final items = (res['entries'] as List<NahjEntryModel>?) ?? [];
        if (items.isEmpty) break;
        collected.addAll(items);
        hasMorePages = res['hasMore'] == true;
        page++;
      }
    } catch (_) {
      collected.addAll(repository.localDataSource.getCachedEntries(category));
    }
    if (collected.isNotEmpty) {
      _categorySearchCache[category] = collected;
    }
    return collected;
  }

  List<NahjEntryModel> get displayedEntries {
    if (showOnlyBookmarks.value) {
      if (searchQuery.value.trim().isEmpty) {
        return bookmarkedEntries;
      }
      final query = normalizeArabic(searchQuery.value);
      return bookmarkedEntries.where((e) {
        final haystack = normalizeArabic(
          '${e.titleArabic} ${e.excerptArabic ?? ''} ${e.bodyArabic ?? ''}',
        );
        return haystack.contains(query);
      }).toList();
    }
    return entries;
  }
}
