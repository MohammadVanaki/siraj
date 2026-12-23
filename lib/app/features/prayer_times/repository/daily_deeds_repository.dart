import '../model/daily_deed_model.dart';

/// واجهة مصدر بيانات أعمال اليوم.
/// عند جاهزية الـ Backend يمكن إنشاء RemoteDailyDeedsRepository
/// وتمريره للـ Controller دون أي تعديل على واجهة المستخدم.
abstract class DailyDeedsRepository {
  Future<List<DailyDeedItem>> getDailyDeeds({
    required DateTime date,
    required int hijriMonth,
    required int hijriDay,
  });
}

/// مصدر بيانات محلي افتراضي لأعمال الأيام (يُستخدم حالياً وكـ Fallback عند انقطاع الشبكة)
class LocalDailyDeedsRepository implements DailyDeedsRepository {
  const LocalDailyDeedsRepository();

  static const Map<int, List<DailyDeedItem>> _weekdayDeeds = {
    DateTime.saturday: [
      DailyDeedItem(
        id: 'sat_1',
        title: 'زيارة النبي الأكرم (ص)',
        description: 'يستحب في يوم السبت قراءة زيارة النبي محمد (صلى الله عليه وآله).',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'sat_2',
        title: 'دعاء يوم السبت',
        description: 'قراءة دعاء يوم السبت المأثور: «بِسْمِ اللَّهِ كَلِمَةِ الْمُعْتَصِمِينَ...»',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'sat_3',
        title: 'تسبيح يوم السبت (١٠٠ مرة)',
        description: 'قول «يَا رَبَّ الْعَالَمِينَ» مائة مرة.',
        order: 3,
      ),
    ],
    DateTime.sunday: [
      DailyDeedItem(
        id: 'sun_1',
        title: 'زيارة أمير المؤمنين (ع) والزهراء (ع)',
        description: 'يوم الأحد باسم أمير المؤمنين (ع) والسيدة فاطمة الزهراء (ع) وتستحب زيارتهما فيه.',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'sun_2',
        title: 'دعاء يوم الأحد',
        description: 'قراءة دعاء يوم الأحد المأثور: «بِسْمِ اللَّهِ الَّذِي لا أَرْجُو إِلَّا فَضْلَهُ...»',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'sun_3',
        title: 'تسبيح يوم الأحد (١٠٠ مرة)',
        description: 'قول «يَا ذَا الْجَلالِ وَ الإِكْرَامِ» مائة مرة.',
        order: 3,
      ),
    ],
    DateTime.monday: [
      DailyDeedItem(
        id: 'mon_1',
        title: 'زيارة الإمامين الحسن والحسين (ع)',
        description: 'يوم الإثنين باسم الإمام الحسن والإمام الحسين (عليهما السلام) وتستحب زيارتهما فيه.',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'mon_2',
        title: 'دعاء يوم الإثنين',
        description: 'قراءة دعاء يوم الإثنين المأثور: «الْحَمْدُ لِلَّهِ الَّذِي لَمْ يُشْهِدْ أَحَداً حِينَ فَطَرَ السَّمَاوَاتِ...»',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'mon_3',
        title: 'صيام يوم الإثنين والصدقة',
        description: 'يستحب صيام يوم الإثنين وإخراج الصدقة لدفع البلاء.',
        order: 3,
      ),
    ],
    DateTime.tuesday: [
      DailyDeedItem(
        id: 'tue_1',
        title: 'زيارة الأئمة السجاد والباقر والصادق (ع)',
        description: 'يوم الثلاثاء باسم الإمام زين العابدين والباقر والصادق (عليهم السلام).',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'tue_2',
        title: 'دعاء يوم الثلاثاء',
        description: 'قراءة دعاء يوم الثلاثاء المأثور: «الْحَمْدُ لِلَّهِ وَ الْحَمْدُ حَقُّهُ كَمَا يَسْتَحِقُّهُ...»',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'tue_3',
        title: 'تسبيح يوم الثلاثاء (١٠٠ مرة)',
        description: 'قول «يَا أَرْحَمَ الرَّاحِمِينَ» مائة مرة.',
        order: 3,
      ),
    ],
    DateTime.wednesday: [
      DailyDeedItem(
        id: 'wed_1',
        title: 'زيارة الأئمة الكاظم والرضا والجواد والهادي (ع)',
        description: 'يوم الأربعاء باسم الإمام موسى بن جعفر والرضا والجواد والهادي (عليهم السلام).',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'wed_2',
        title: 'دعاء يوم الأربعاء',
        description: 'قراءة دعاء يوم الأربعاء المأثور: «الْحَمْدُ لِلَّهِ الَّذِي جَعَلَ اللَّيْلَ لِبَاساً...»',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'wed_3',
        title: 'تسبيح يوم الأربعاء (١٠٠ مرة)',
        description: 'قول «يَا حَيُّ يَا قَيُّومُ» مائة مرة.',
        order: 3,
      ),
    ],
    DateTime.thursday: [
      DailyDeedItem(
        id: 'thu_1',
        title: 'زيارة الإمام الحسن العسكري (ع)',
        description: 'يوم الخميس باسم الإمام الحسن العسكري (عليه السلام) وتستحب زيارته فيه.',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'thu_2',
        title: 'دعاء كميل (ليلة الجمعة)',
        description: 'يستحب إحياء ليلة الجمعة بقراءة دعاء كميل بن زياد والاستغفار.',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'thu_3',
        title: 'الصلوات على محمد وآل محمد',
        description: 'الإكثار من الصلاة على النبي وآله في عشية الخميس وليلة الجمعة.',
        order: 3,
      ),
    ],
    DateTime.friday: [
      DailyDeedItem(
        id: 'fri_1',
        title: 'دعاء الندبة وزيارة آل يس',
        description: 'يوم الجمعة هو يوم الإمام المهدي المنتظر (عج)، وتستحب قراءة دعاء الندبة وزيارة آل يس.',
        reference: 'مفاتيح الجنان',
        order: 1,
      ),
      DailyDeedItem(
        id: 'fri_2',
        title: 'غُسل الجمعة وقراءة سورة الكهف',
        description: 'يستحب الاغتسال يوم الجمعة، التطيب، وقراءة سورة الكهف والجمعة.',
        reference: 'مفاتيح الجنان',
        order: 2,
      ),
      DailyDeedItem(
        id: 'fri_3',
        title: 'دعاء السمات عند الغروب',
        description: 'قراءة دعاء السمات في آخر ساعة من نهار يوم الجمعة.',
        reference: 'مفاتيح الجنان',
        order: 3,
      ),
    ],
  };

  @override
  Future<List<DailyDeedItem>> getDailyDeeds({
    required DateTime date,
    required int hijriMonth,
    required int hijriDay,
  }) async {
    return _weekdayDeeds[date.weekday] ?? const [];
  }
}
