import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import '../model/daily_deed_model.dart';
import '../repository/daily_deeds_repository.dart';

/// کنترلر مدیریت أعمال اليوم با معماری جدا از لایه داده (Repository Pattern)
class DailyDeedsController extends GetxController {
  final DailyDeedsRepository _repository;

  DailyDeedsController({DailyDeedsRepository? repository})
      : _repository = repository ?? const LocalDailyDeedsRepository();

  static DailyDeedsController get to {
    if (!Get.isRegistered<DailyDeedsController>()) {
      return Get.put(DailyDeedsController());
    }
    return Get.find<DailyDeedsController>();
  }

  final RxList<DailyDeedItem> deeds = <DailyDeedItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isExpanded = false.obs;
  final RxnString errorMessage = RxnString();

  void toggleExpanded() => isExpanded.toggle();

  DateTime? _lastLoadedDate;

  @override
  void onInit() {
    super.onInit();
    loadTodayDeeds();
  }

  Future<void> loadTodayDeeds({bool forceRefresh = false}) async {
    final now = DateTime.now();
    if (!forceRefresh &&
        _lastLoadedDate != null &&
        _lastLoadedDate!.year == now.year &&
        _lastLoadedDate!.month == now.month &&
        _lastLoadedDate!.day == now.day &&
        deeds.isNotEmpty) {
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final hijri = HijriCalendar.now();
      final result = await _repository.getDailyDeeds(
        date: now,
        hijriMonth: hijri.hMonth,
        hijriDay: hijri.hDay,
      );
      final sorted = List<DailyDeedItem>.from(result)
        ..sort((a, b) => a.order.compareTo(b.order));
      deeds.assignAll(sorted);
      _lastLoadedDate = now;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
