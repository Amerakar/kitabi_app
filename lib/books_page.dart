import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import 'book_page.dart';

class InventoryView extends StatefulWidget {
  const InventoryView({super.key, this.showAppBar = false});

  /// Set true only when pushing InventoryView directly outside MainTabs.
  final bool showAppBar;

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final books = state.filteredBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              title: Text(state.tr('إدارة الكتب', 'Books')),
            )
          : null,
      body: Material(
        color: AppColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: TextField(
                controller: _search,
                onChanged: state.setQuery,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.cardSurface,
                  hintText: state.tr(
                    'ابحثي بالاسم أو المؤلف أو التصنيف...',
                    'Search title, author, or category...',
                  ),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _search.clear();
                            state.setQuery('');
                          },
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chips = <Widget>[
                    ChoiceChip(
                      label: Text(state.tr('الكل', 'All')),
                      selected: state.categoryFilter == null,
                      onSelected: (_) => state.setCategory(null),
                    ),
                    ...state.categories.map(
                      (cat) => ChoiceChip(
                        label: Text(cat),
                        selected: state.categoryFilter == cat,
                        onSelected: (_) => state.setCategory(cat),
                      ),
                    ),
                  ];

                  if (constraints.maxWidth >= 680) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: chips,
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        for (var i = 0; i < chips.length; i++) ...[
                          chips[i],
                          if (i != chips.length - 1) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: books.isEmpty
                  ? Center(
                      child: Text(
                        state.tr('لا توجد كتب مطابقة.', 'No matching books.'),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 1180
                            ? 4
                            : constraints.maxWidth >= 820
                                ? 3
                                : constraints.maxWidth >= 520
                                    ? 2
                                    : 1;
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 204,
                          ),
                          itemCount: books.length,
                          itemBuilder: (_, i) => _BookTile(
                            book: books[i],
                            state: state,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.state});

  final ShelfBook book;
  final ShelfState state;

  @override
  Widget build(BuildContext context) {
    final stockColor = book.outOfStock
        ? AppColors.danger
        : book.lowStock
            ? AppColors.warning
            : AppColors.success;

    return Card(
      color: AppColors.cardSurface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => SingleBookView(bookId: book.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                ),
              ),
              const Spacer(),
              const Divider(height: 18, color: AppColors.borderLight),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          state.money(book.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      book.outOfStock
                          ? state.tr('نفد', 'Out')
                          : '${book.copies} ${state.tr('نسخة', 'pcs')}',
                      style: TextStyle(
                        color: stockColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
