class SalatiMarja {
  final int id;
  final String name;
  final String title;

  const SalatiMarja({
    required this.id,
    required this.name,
    required this.title,
  });
}

enum SalatiFiqhCategory {
  orderAndPriority,
  travelerAndSick,
  women,
  intentionalAndUnintentional,
  niyabah,
}

extension SalatiFiqhCategoryX on SalatiFiqhCategory {
  String get arabicTitle {
    switch (this) {
      case SalatiFiqhCategory.orderAndPriority:
        return 'الترتيب والأداء والقضاء';
      case SalatiFiqhCategory.travelerAndSick:
        return 'أحكام المسافر والمريض';
      case SalatiFiqhCategory.women:
        return 'الأحكام الخاصة بالنساء';
      case SalatiFiqhCategory.intentionalAndUnintentional:
        return 'الفائتة عمداً أو سهواً';
      case SalatiFiqhCategory.niyabah:
        return 'النيابة عن الغير';
    }
  }
}

class SalatiFiqhRuling {
  final String id;
  final int marjaId; // 0 = consensus / all, 1 = Sistani, 2 = Khamenei, 3 = Al-Hakim, 4 = Al-Najafi
  final SalatiFiqhCategory category;
  final String title;
  final String summary;
  final String sourceReference;

  const SalatiFiqhRuling({
    required this.id,
    required this.marjaId,
    required this.category,
    required this.title,
    required this.summary,
    required this.sourceReference,
  });
}

class SalatiFiqhCatalog {
  static const List<SalatiMarja> maraji = [
    SalatiMarja(
      id: 1,
      name: 'السيد علي السيستاني',
      title: 'دام ظله الوارف',
    ),
    SalatiMarja(
      id: 2,
      name: 'السيد علي الخامنئي',
      title: 'دام ظله الوارف',
    ),
    SalatiMarja(
      id: 3,
      name: 'السيد محمد سعيد الحكيم',
      title: 'قدس سره',
    ),
    SalatiMarja(
      id: 4,
      name: 'الشيخ بشير النجفي',
      title: 'دام ظله الوارف',
    ),
  ];

  static const List<SalatiFiqhRuling> rulings = [
    SalatiFiqhRuling(
      id: 'order_1',
      marjaId: 1,
      category: SalatiFiqhCategory.orderAndPriority,
      title: 'الترتيب بين الصلوات الفائتة وصلوات الأداء',
      summary:
          'لا يجب الترتيب بين صلوات القضاء المختلفة إلا في الفوائت المترتبة في يوم واحد كالظهر والعصر أو المغرب والعشاء من نفس اليوم. كما يجوز الإتيان بالحاضرة قبل القضاء وإن كان يُستحب تقديم القضاء إذا لم يفت وقت الفضيلة.',
      sourceReference: 'منهاج الصالحين - كتاب الصلاة / فصل في صلاة القضاء',
    ),
    SalatiFiqhRuling(
      id: 'order_2',
      marjaId: 2,
      category: SalatiFiqhCategory.orderAndPriority,
      title: 'الترتيب في قضاء الصلوات الفائتة',
      summary:
          'يجب مراعاة الترتيب في القضاء بين الظهرين والعشاءين من يوم واحد، وأما بين فوائت الأيام المتعددة فلا يجب الترتيب على الأحوط استحباباً مراعاته.',
      sourceReference: 'أجوبة الاستفتاءات - أحكام القضاء',
    ),
    SalatiFiqhRuling(
      id: 'order_3',
      marjaId: 3,
      category: SalatiFiqhCategory.orderAndPriority,
      title: 'تقديم الحاضرة أم القضاء عند ضيق الوقت',
      summary:
          'إذا ضاق وقت الصلاة الحاضرة وجب تقديمها فوراً، ولا يجوز تأخيرها لقضاء فائتة سابقة؛ أما مع سعة الوقت فالأمر موسع.',
      sourceReference: 'منهاج الصالحين - مبحث القضاء',
    ),
    SalatiFiqhRuling(
      id: 'order_4',
      marjaId: 4,
      category: SalatiFiqhCategory.orderAndPriority,
      title: 'الترتيب بين صلوات القضاء المتعددة',
      summary:
          'الأحوط استحباباً مراعاة الترتيب بين الصلوات الفائتة في أيام متعددة، ويجب الترتيب في المترتبتين من يوم واحد كالظهر والعصر.',
      sourceReference: 'منهاج الصالحين - فصل في قضاء الصلوات',
    ),
    SalatiFiqhRuling(
      id: 'travel_1',
      marjaId: 0,
      category: SalatiFiqhCategory.travelerAndSick,
      title: 'قضاء صلاة السفر والحضر',
      summary:
          'تُقضى الصلاة كما فاتت؛ فإذا فاتت في الحضر قُضيت تماماً حتى لو كان المصلي مسافراً حال القضاء، وإذا فاتت في السفر قُضيت قصراً (ركعتين للرباعية) حتى لو قضاها في وطنه.',
      sourceReference: 'العروة الوثقى وفتاوى المراجع العظام',
    ),
    SalatiFiqhRuling(
      id: 'travel_2',
      marjaId: 0,
      category: SalatiFiqhCategory.travelerAndSick,
      title: 'قضاء صلاة المريض',
      summary:
          'إذا تمكن المريض من الصلاة جالساً أو مضطجعاً أو بالإيماء في الوقت وجبت عليه في وقتها، أما إذا أُغمي عليه مستوعباً للوقت دون تقصير في المقدمات فلا قضاء عليه عند معظم الفقهاء، وإلا وجب القضاء بحسب القدرة.',
      sourceReference: 'الرسائل العملية - أحكام صلاة المريض والقضاء',
    ),
    SalatiFiqhRuling(
      id: 'women_1',
      marjaId: 0,
      category: SalatiFiqhCategory.women,
      title: 'حكم الصلاة الفائتة في أيام الحيض والنفاس',
      summary:
          'لا يجب على المرأة قضاء الصلوات اليومية التي فاتتها أثناء مدة الحيض أو النفاس، بخلاف الصوم الذي يجب قضاؤه.',
      sourceReference: 'متفق عليه في فقه الإمامية الاثني عشرية',
    ),
    SalatiFiqhRuling(
      id: 'women_2',
      marjaId: 1,
      category: SalatiFiqhCategory.women,
      title: 'حكم الاستحاضة وصلوات القضاء',
      summary:
          'الاستحاضة لا تُسقط الصلاة ولا تمنع من وجوب القضاء، فتؤدي المستحاضة صلاتها وفق وظيفتها (القليلة أو المتوسطة أو الكثيرة) وتقضي ما فاتها.',
      sourceReference: 'منهاج الصالحين - كتاب الطهارة / الاستحاضة',
    ),
    SalatiFiqhRuling(
      id: 'intent_1',
      marjaId: 0,
      category: SalatiFiqhCategory.intentionalAndUnintentional,
      title: 'قضاء ما فات عمداً أو نسياناً أو جهلاً',
      summary:
          'يجب قضاء كل صلاة واجبة فاتت في وقتها سواء كان الترك عمداً مع التوبة والاستغفار، أو سهواً، أو جهلاً، أو لنوم مستغرق. وإذا شك في عدد الفوائت اقتصر على القدر المتيقن.',
      sourceReference: 'الرسائل العملية - باب القضاء',
    ),
    SalatiFiqhRuling(
      id: 'niyabah_1',
      marjaId: 0,
      category: SalatiFiqhCategory.niyabah,
      title: 'قضاء الولد الأكبر والنيابة عن الغير',
      summary:
          'يجوز القضاء نيابةً عن الميت تبرعاً أو بالإجارة، بل يجب على الولد الأكبر (الأحوط وجوباً أو فتوىً حسب المرجع) قضاء ما فات الأب من صلاة وصيام لم يتركها عن عناد وطغيان، كما لا تصح النيابة عن الحي في الفرائض اليومية.',
      sourceReference: 'الرسائل العملية - فصل في قضاء الولي والنيابة',
    ),
  ];

  static List<SalatiFiqhRuling> rulingsForMarja(int marjaId) {
    return rulings.where((r) => r.marjaId == 0 || r.marjaId == marjaId).toList();
  }
}
