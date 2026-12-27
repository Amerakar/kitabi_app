class BookModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String authorAr;
  final String authorEn;
  final String categoryAr;
  final String categoryEn;
  final String descriptionAr;
  final String descriptionEn;
  final int availableQuantity;
  final double rentalPricePerDay;
  final bool isFavorite;

  const BookModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.authorAr,
    required this.authorEn,
    required this.categoryAr,
    required this.categoryEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.availableQuantity,
    required this.rentalPricePerDay,
    this.isFavorite = false,
  });

  bool get isAvailable => availableQuantity > 0;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String author(bool isArabic) => isArabic ? authorAr : authorEn;
  String category(bool isArabic) => isArabic ? categoryAr : categoryEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;

  BookModel copyWith({
    String? id,
    String? titleAr,
    String? titleEn,
    String? authorAr,
    String? authorEn,
    String? categoryAr,
    String? categoryEn,
    String? descriptionAr,
    String? descriptionEn,
    int? availableQuantity,
    double? rentalPricePerDay,
    bool? isFavorite,
  }) {
    return BookModel(
      id: id ?? this.id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      authorAr: authorAr ?? this.authorAr,
      authorEn: authorEn ?? this.authorEn,
      categoryAr: categoryAr ?? this.categoryAr,
      categoryEn: categoryEn ?? this.categoryEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      rentalPricePerDay: rentalPricePerDay ?? this.rentalPricePerDay,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

const List<BookModel> sampleBooks = [
  BookModel(
    id: '1',
    titleAr: 'البرمجة النظيفة ببساطة',
    titleEn: 'Clean Code Essentials',
    authorAr: 'د. طارق منصور',
    authorEn: 'Dr. Tariq Mansour',
    categoryAr: 'برمجة',
    categoryEn: 'Programming',
    descriptionAr:
        'دليل عملي لكتابة كود واضح وقابل للصيانة مع أمثلة تطبيقية وأنماط تنظيمية حديثة.',
    descriptionEn:
        'A practical guide to writing clear, maintainable code with real-world examples.',
    availableQuantity: 4,
    rentalPricePerDay: 2.5,
    isFavorite: true,
  ),
  BookModel(
    id: '2',
    titleAr: 'أساسيات تصميم الواجهات',
    titleEn: 'UI Design Foundations',
    authorAr: 'سلمى الحسن',
    authorEn: 'Salma Al-Hassan',
    categoryAr: 'تصميم',
    categoryEn: 'Design',
    descriptionAr:
        'قواعد الألوان، التباين، والطباعة لبناء واجهات قراءة وتصفح مريحة وجذابة.',
    descriptionEn:
        'Color rules, contrast, and typography for calm, readable interfaces.',
    availableQuantity: 3,
    rentalPricePerDay: 2.0,
    isFavorite: false,
  ),
  BookModel(
    id: '3',
    titleAr: 'معمارية الحواسيب والشبكات',
    titleEn: 'Computer Architecture & Networks',
    authorAr: 'م. كريم النجار',
    authorEn: 'Eng. Karim Al-Najjar',
    categoryAr: 'هندسة',
    categoryEn: 'Engineering',
    descriptionAr:
        'شرح مبسط لبنية المعالجات، الدوائر المنطقية، وبروتوكولات التوجيه في الشبكات.',
    descriptionEn:
        'Clear coverage of processor architecture, logic circuits, and routing.',
    availableQuantity: 0,
    rentalPricePerDay: 3.0,
    isFavorite: false,
  ),
  BookModel(
    id: '4',
    titleAr: 'ظلال المدينة القديمة',
    titleEn: 'Shadows of the Old City',
    authorAr: 'ليلى الدمشقي',
    authorEn: 'Layla Al-Dimashqi',
    categoryAr: 'روايات',
    categoryEn: 'Fiction',
    descriptionAr:
        'رواية درامية مشوقة تتقاطع فيها الذكريات مع خيارات الشخصيات المصيرية.',
    descriptionEn:
        'A dramatic novel where memories intersect with fateful character choices.',
    availableQuantity: 6,
    rentalPricePerDay: 1.5,
    isFavorite: false,
  ),
  BookModel(
    id: '5',
    titleAr: 'العادات الذرية',
    titleEn: 'Atomic Habits',
    authorAr: 'جيمس كلير',
    authorEn: 'James Clear',
    categoryAr: 'تطوير ذات',
    categoryEn: 'Self-Development',
    descriptionAr:
        'دليل عملي لبناء عادات إيجابية صغيرة والتخلص من العادات السلبية لإحداث تغيير حقيقي.',
    descriptionEn:
        'A practical framework for building good habits and breaking bad ones through small daily changes.',
    availableQuantity: 5,
    rentalPricePerDay: 2.0,
    isFavorite: true,
  ),
  BookModel(
    id: '6',
    titleAr: 'ثلاثية غرناطة',
    titleEn: 'The Granada Trilogy',
    authorAr: 'رضوى عاشور',
    authorEn: 'Radwa Ashour',
    categoryAr: 'روايات تاريخية',
    categoryEn: 'Historical Fiction',
    descriptionAr:
        'ملحمة إنسانية مؤثرة تروي قصة عائلة أندلسية بعد سقوط غرناطة عبر عدة أجيال.',
    descriptionEn:
        'A moving historical epic following an Andalusian family across generations after the fall of Granada.',
    availableQuantity: 2,
    rentalPricePerDay: 1.5,
    isFavorite: false,
  ),
  BookModel(
    id: '7',
    titleAr: 'قواعد العشق الأربعون',
    titleEn: 'The Forty Rules of Love',
    authorAr: 'إليف شافاق',
    authorEn: 'Elif Shafak',
    categoryAr: 'روايات',
    categoryEn: 'Fiction',
    descriptionAr:
        'رواية تجمع بين خطين زمنيين وتستعرض رحلة روحية مستلهمة من جلال الدين الرومي.',
    descriptionEn:
        'A novel weaving two parallel timelines exploring love and spirituality inspired by Rumi.',
    availableQuantity: 4,
    rentalPricePerDay: 1.75,
    isFavorite: false,
  ),
  BookModel(
    id: '8',
    titleAr: 'يوتوبيا',
    titleEn: 'Utopia',
    authorAr: 'أحمد خالد توفيق',
    authorEn: 'Ahmed Khaled Tawfik',
    categoryAr: 'روايات',
    categoryEn: 'Fiction',
    descriptionAr:
        'رواية ديستوبية مشوقة تتناول الفجوة الطبقية والاجتماعية في مجتمع مستقبلي.',
    descriptionEn:
        'A gripping dystopian novel exploring class division and social collapse in a near-future society.',
    availableQuantity: 3,
    rentalPricePerDay: 1.5,
    isFavorite: false,
  ),
  BookModel(
    id: '9',
    titleAr: 'الخيميائي',
    titleEn: 'The Alchemist',
    authorAr: 'باولو كويلو',
    authorEn: 'Paulo Coelho',
    categoryAr: 'روايات',
    categoryEn: 'Fiction',
    descriptionAr:
        'رحلة شاب أندلسي يسافر بحثاً عن كنزه وحلمه الشخصي ويكتشف معنى الشغف والحياة.',
    descriptionEn:
        'The story of a young shepherd traveling in search of treasure and his personal legend.',
    availableQuantity: 7,
    rentalPricePerDay: 1.5,
    isFavorite: false,
  ),
  BookModel(
    id: '10',
    titleAr: 'مقدمة ابن خلدون',
    titleEn: 'The Muqaddimah',
    authorAr: 'ابن خلدون',
    authorEn: 'Ibn Khaldun',
    categoryAr: 'تاريخ وفلسفة',
    categoryEn: 'History & Philosophy',
    descriptionAr:
        'عمل تأسيسي في علم الاجتماع والتاريخ وتحليل أسباب صعود الدول والحضارات وانهيارها.',
    descriptionEn:
        'A foundational work on sociology, history, and the rise and fall of civilizations.',
    availableQuantity: 1,
    rentalPricePerDay: 2.25,
    isFavorite: false,
  ),
];