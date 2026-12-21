import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/order.dart';
import 'book_page.dart';

class SummaryView extends StatelessWidget {
  const SummaryView({super.key});

  Future<void> _pickRange(BuildContext context) async {
    final state = context.read<ShelfState>();
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: state.range,
    );
    if (picked != null && context.mounted) {
      state.setRange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final summary = state.buildSummary();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.date_range_outlined),
            title: Text(state.tr('الفترة الزمنية للتقرير', 'Report Period')),
            subtitle: Text(
              '${state.shortDate(state.range.start)}  →  ${state.shortDate(state.range.end)}',
            ),
            trailing: FilledButton.tonal(
              onPressed: () => _pickRange(context),
              child: Text(state.tr('تغيير', 'Change')),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          state.tr('تقرير الطلبيات والإيرادات', 'Orders & Revenue Report'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _StatRow(
                  label: state.tr('عدد الطلبيات', 'Total Orders'),
                  value: '${summary.ordersCount}',
                ),
                _StatRow(
                  label: state.tr('النسخ المطلوبة', 'Ordered Copies'),
                  value: '${summary.orderedCopies}',
                ),
                _StatRow(
                  label: state.tr('إجمالي الإيرادات', 'Total Revenue'),
                  value: state.money(summary.totalRevenue),
                ),
                _StatRow(
                  label: state.tr('المدفوع', 'Paid'),
                  value: state.money(summary.paidRevenue),
                ),
                _StatRow(
                  label: state.tr('غير المدفوع', 'Unpaid'),
                  value: state.money(summary.unpaidRevenue),
                ),
                const Divider(height: 20),
                ...ShipmentState.values.map(
                  (s) => _StatRow(
                    label: state.shipmentLabel(s),
                    value: '${summary.byShipment[s] ?? 0}',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          state.tr('تقرير المخزون', 'Inventory Report'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _StatRow(
                  label: state.tr('عدد العناوين', 'Distinct Titles'),
                  value: '${summary.titlesCount}',
                ),
                _StatRow(
                  label: state.tr('مجموع النسخ المتوفرة', 'Copies in Stock'),
                  value: '${summary.totalStockCopies}',
                ),
                _StatRow(
                  label: state.tr('القيمة الكلية للمخزون', 'Stock Value'),
                  value: state.money(summary.totalStockValue),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          state.tr('تنبيهات نفاد أو نقص المخزون', 'Low / Out-of-Stock Books'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        if (summary.alertBooks.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                state.tr('لا توجد نواقص حالياً.', 'No stock alerts.'),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: summary.alertBooks
                  .map(
                    (book) => ListTile(
                      leading: Icon(
                        book.outOfStock
                            ? Icons.error_outline
                            : Icons.warning_amber_rounded,
                        color: book.outOfStock
                            ? Colors.red.shade700
                            : Colors.orange.shade800,
                      ),
                      title: Text(book.title),
                      subtitle: Text(book.category),
                      trailing: Text(
                        book.outOfStock
                            ? state.tr('نفد', 'Out')
                            : '${book.copies}',
                        style: TextStyle(
                          color: book.outOfStock
                              ? Colors.red.shade700
                              : Colors.orange.shade800,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => SingleBookView(bookId: book.id),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
