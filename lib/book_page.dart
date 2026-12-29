import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../theme/app_colors.dart';
import 'book_view.dart';

class SingleBookView extends StatelessWidget {
  const SingleBookView({super.key, required this.bookId});

  final int bookId;

  Future<void> _confirmRemove(BuildContext context) async {
    final state = context.read<ShelfState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: Text(
          state.tr('حذف الكتاب', 'Delete Book'),
          style: const TextStyle(color: AppColors.textDark),
        ),
        content: Text(
          state.tr('هل تريدين حذف هذا الكتاب نهائياً؟', 'Delete this book?'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(state.tr('إلغاء', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(state.tr('حذف', 'Delete')),
          ),
        ],
      ),
    );

    if (ok != true || !context.mounted) return;
    state.removeBook(bookId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.tr('تم حذف الكتاب.', 'Book deleted.'))),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final book = state.bookById(bookId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        title: Text(state.tr('تفاصيل الكتاب', 'Book Details')),
        actions: [
          if (book != null) ...[
            IconButton(
              tooltip: state.tr('تعديل', 'Edit'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => EditBookView(existing: book),
                ),
              ),
            ),
            IconButton(
              tooltip: state.tr('حذف', 'Delete'),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmRemove(context),
            ),
          ],
        ],
      ),
      body: Material(
        color: AppColors.background,
        child: book == null
            ? Center(
                child: Text(
                  state.tr('الكتاب غير موجود.', 'Book not found.'),
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Card(
                      color: AppColors.cardSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppColors.borderLight),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softLavender,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                book.category,
                                style: const TextStyle(
                                  color: AppColors.deepPurple,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              book.title,
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${state.tr('المؤلف', 'Author')}: ${book.author}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            const Divider(
                              height: 28,
                              color: AppColors.borderLight,
                            ),
                            _InfoLine(
                              label: state.tr('السعر', 'Price'),
                              value: state.money(book.price),
                            ),
                            const SizedBox(height: 10),
                            _InfoLine(
                              label: state.tr('الكمية المتوفرة', 'Quantity'),
                              value: '${book.copies}',
                            ),
                            const SizedBox(height: 10),
                            _InfoLine(
                              label: state.tr('قيمة المخزون', 'Stock Value'),
                              value: state.money(book.inventoryValue),
                            ),
                            const Divider(
                              height: 28,
                              color: AppColors.borderLight,
                            ),
                            Text(
                              state.tr('الوصف', 'Description'),
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              book.about,
                              style: const TextStyle(
                                color: AppColors.textDark,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(width: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
