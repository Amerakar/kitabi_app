import '../../../../models/book_model.dart';
import 'book.dart';

extension ShelfBookMapper on ShelfBook {
  /// تحويل كتاب من نموذج الرف/الأدمن إلى BookModel المتوافق مع واجهة التصفح والمفضلة.
  BookModel toBookModel({
    String? titleAr,
    String? titleEn,
    String? authorAr,
    String? authorEn,
    String? categoryAr,
    String? categoryEn,
    String? descriptionAr,
    String? descriptionEn,
    bool isFavorite = false,
  }) {
    final resolvedTitleAr = titleAr ?? title;
    final resolvedTitleEn = titleEn ?? title;
    final resolvedAuthorAr = authorAr ?? author;
    final resolvedAuthorEn = authorEn ?? author;
    final resolvedCategoryAr = categoryAr ?? category;
    final resolvedCategoryEn = categoryEn ?? category;
    final resolvedDescAr = descriptionAr ?? about;
    final resolvedDescEn = descriptionEn ?? about;

    return BookModel(
      id: id.toString(),
      titleAr: resolvedTitleAr,
      titleEn: resolvedTitleEn,
      authorAr: resolvedAuthorAr,
      authorEn: resolvedAuthorEn,
      categoryAr: resolvedCategoryAr,
      categoryEn: resolvedCategoryEn,
      descriptionAr: resolvedDescAr,
      descriptionEn: resolvedDescEn,
      availableQuantity: copies < 0 ? 0 : copies,
      rentalPricePerDay: price,
      isFavorite: isFavorite,
    );
  }
}

extension BookModelShelfMapper on BookModel {
  /// تحويل عكسي عند الحاجة لتمرير الكتاب إلى شاشات أو دوال تتوقع ShelfBook.
  ShelfBook toShelfBook({
    int? numericId,
    bool useArabic = true,
  }) {
    return ShelfBook(
      id: numericId ?? int.tryParse(id) ?? 0,
      title: title(useArabic),
      category: category(useArabic),
      author: author(useArabic),
      copies: availableQuantity,
      price: rentalPricePerDay,
      about: description(useArabic),
    );
  }
}