import 'package:mawsueat/app/core/common/constants/constants.dart';

enum QuranLastReadType { surah, mushaf }

/// مدل ذخیره خودکار آخرین محل قرائت قرآن
class QuranLastReadModel {
  static const String storageKey = 'quran_last_read';

  final QuranLastReadType type;
  final int surahNumber;
  final String surahName;
  final int? ayahNumber;
  final int? pageNumber;
  final double? scrollOffset;
  final bool isMushafView;
  final DateTime updatedAt;

  const QuranLastReadModel({
    required this.type,
    required this.surahNumber,
    required this.surahName,
    this.ayahNumber,
    this.pageNumber,
    this.scrollOffset,
    this.isMushafView = false,
    required this.updatedAt,
  });

  factory QuranLastReadModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? QuranLastReadType.surah.name;
    return QuranLastReadModel(
      type: typeName == QuranLastReadType.mushaf.name
          ? QuranLastReadType.mushaf
          : QuranLastReadType.surah,
      surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 1,
      surahName: (json['surahName'] as String?) ?? 'الفاتحة',
      ayahNumber: (json['ayahNumber'] as num?)?.toInt(),
      pageNumber: (json['pageNumber'] as num?)?.toInt(),
      scrollOffset: (json['scrollOffset'] as num?)?.toDouble(),
      isMushafView: (json['isMushafView'] as bool?) ??
          (typeName == QuranLastReadType.mushaf.name),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'surahNumber': surahNumber,
      'surahName': surahName,
      if (ayahNumber != null) 'ayahNumber': ayahNumber,
      if (pageNumber != null) 'pageNumber': pageNumber,
      if (scrollOffset != null) 'scrollOffset': scrollOffset,
      'isMushafView': isMushafView,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static QuranLastReadModel? loadFromStorage() {
    final raw = Constants.localStorage.read(storageKey);
    if (raw is Map) {
      return QuranLastReadModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  static void saveToStorage(QuranLastReadModel model) {
    Constants.localStorage.write(storageKey, model.toJson());
  }
}
