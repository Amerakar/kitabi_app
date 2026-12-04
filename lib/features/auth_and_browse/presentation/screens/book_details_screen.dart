import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/session/app_session_controller.dart';
import '../../../../models/book_model.dart';

class BookDetailsScreen extends StatelessWidget {
  final String bookId;
  final LocaleController localeController;
  final AppSessionController sessionController;

  const BookDetailsScreen({
    super.key,
    required this.bookId,
    required this.localeController,
    required this.sessionController,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = localeController.isArabic;

    return AnimatedBuilder(
      animation: sessionController,
      builder: (context, _) {
        final BookModel? book = sessionController.findBookById(bookId);
        if (book == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.background,
            ),
            body: Center(
              child: Text(
                isArabic ? 'الكتاب غير متوفر' : 'Book not found',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.background,
            title: Text(
              isArabic ? 'تفاصيل الكتاب' : 'Book Details',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: () => sessionController.toggleFavorite(book.id),
                icon: Icon(
                  book.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: book.isFavorite
                      ? AppColors.favoriteRose
                      : AppColors.background,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // غلاف تعريفي مستوحى من Wattpad
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 96,
                        height: 128,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.accentLight,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 46,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        book.title(isArabic),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.author(isArabic),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          Chip(
                            label: Text(book.category(isArabic)),
                            backgroundColor: AppColors.surfaceTint,
                            labelStyle: const TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(
                            label: Text(
                              book.isAvailable
                                  ? (isArabic ? 'متوفر' : 'Available')
                                  : (isArabic ? 'غير متوفر' : 'Unavailable'),
                            ),
                            backgroundColor: book.isAvailable
                                ? AppColors.badgeSoftGreen
                                : AppColors.surfaceTint,
                            labelStyle: TextStyle(
                              color: book.isAvailable
                                  ? AppColors.availableGreen
                                  : AppColors.textMuted,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // مؤشرات الكمية والسعر
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: isArabic ? 'الكمية المتوفرة' : 'Available Qty',
                        value: '${book.availableQuantity}',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                        label: isArabic ? 'السعر / يوم' : 'Price / Day',
                        value: '\$${book.rentalPricePerDay.toStringAsFixed(1)}',
                        icon: Icons.payments_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // الوصف
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'نبذة عن الكتاب' : 'Synopsis',
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.description(isArabic),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          height: 1.6,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // زر المفضلة وطلب الاستعارة
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => sessionController.toggleFavorite(book.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: book.isFavorite
                            ? AppColors.favoriteRose
                            : AppColors.primaryDark,
                        side: BorderSide(
                          color: book.isFavorite
                              ? AppColors.favoriteRose
                              : AppColors.primaryDark,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: Icon(
                        book.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                      label: Text(
                        book.isFavorite
                            ? (isArabic ? 'في المفضلة' : 'Saved')
                            : (isArabic ? 'أضيفي للمفضلة' : 'Favorite'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: book.isAvailable
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.primaryDark,
                                      content: Text(
                                        isArabic
                                            ? 'تم إرسال طلب استعارة "${book.titleAr}"'
                                            : 'Rental request sent for "${book.titleEn}"',
                                      ),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isArabic ? 'طلب استعارة' : 'Request Rental',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryDark),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}