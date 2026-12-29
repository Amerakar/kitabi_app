import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import 'book_view.dart';

class SingleBookView extends StatelessWidget {
  const SingleBookView({super.key, required this.bookId});

  final int bookId;

  Future<void> _confirmRemove(BuildContext context) async {
    final state = context.read<ShelfState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.tr('حذف الكتاب', 'Delete Book')),
        content: Text(
          state.tr('هل تريدين حذف هذا الكتاب نهائياً؟', 'Delete this book?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(state.tr('إلغاء', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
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
      appBar: AppBar(
        title: Text(state.tr('تفاصيل الكتاب', 'Book Details')),
        actions: [
          if (book != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => EditBookView(existing: book),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
              onPressed: () => _confirmRemove(context),
            ),
          ],
        ],
      ),
      body: book == null
          ? Center(
              child: Text(state.tr('الكتاب غير موجود.', 'Book not found.')))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Chip(label: Text(book.category)),
                            const SizedBox(height: 10),
                            Text(
                              book.title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${state.tr('المؤلف', 'Author')}: ${book.author}',
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const Divider(height: 28),
                            _InfoLine(
                              label: state.tr('السعر', 'Price'),
                              value: state.money(book.price),
                            ),
                            const SizedBox(height: 8),
                            _InfoLine(
                              label: state.tr('الكمية المتوفرة', 'Quantity'),
                              value: '${book.copies}',
                            ),
                            const SizedBox(height: 8),
                            _InfoLine(
                              label: state.tr('قيمة المخزون', 'Stock Value'),
                              value: state.money(book.inventoryValue),
                            ),
                            const Divider(height: 28),
                            Text(
                              state.tr('الوصف', 'Description'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(book.about,
                                style: const TextStyle(height: 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ],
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
        Text(label, style: TextStyle(color: Colors.grey.shade700)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
