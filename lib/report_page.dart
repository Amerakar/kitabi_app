import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/order.dart';
import '../theme/app_colors.dart';
import 'book_page.dart';

class SummaryView extends StatelessWidget {
  const SummaryView({super.key, this.showAppBar = false});

  /// Set true when opened directly via route outside MainTabs.
  final bool showAppBar;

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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              title: Text(state.tr('التقارير التحليلية', 'Reports')),
            )
          : null,
      body: Material(
        color: AppColors.background,
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            color: AppColors.textDark,
            decoration: TextDecoration.none,
          ),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ReportCard(
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.date_range_outlined,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.tr(
                                'الفترة الزمنية للتقرير',
                                'Report Period',
                              ),
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${state.shortDate(state.range.start)}  →  ${state.shortDate(state.range.end)}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.softLavender,
                        foregroundColor: AppColors.deepPurple,
                      ),
                      onPressed: () => _pickRange(context),
                      child: Text(state.tr('تغيير الفترة', 'Change Range')),
                    ),
                  ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                state.tr(
                  'التقرير الأول: الطلبيات والإيرادات',
                  'Report 1: Orders & Revenue',
                ),
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 10),
              _ReportCard(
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
                    const Divider(height: 22, color: AppColors.borderLight),
                    ...ShipmentState.values.map(
                      (s) => _StatRow(
                        label: state.shipmentLabel(s),
                        value: '${summary.byShipment[s] ?? 0}',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                state.tr(
                  'التقرير الثاني: حالة المخزون',
                  'Report 2: Inventory Health',
                ),
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 10),
              _ReportCard(
                child: Column(
                  children: [
                    _StatRow(
                      label: state.tr('عدد العناوين', 'Distinct Titles'),
                      value: '${summary.titlesCount}',
                    ),
                    _StatRow(
                      label: state.tr(
                        'مجموع النسخ المتوفرة',
                        'Copies in Stock',
                      ),
                      value: '${summary.totalStockCopies}',
                    ),
                    _StatRow(
                      label: state.tr('القيمة الكلية للمخزون', 'Stock Value'),
                      value: state.money(summary.totalStockValue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                state.tr(
                  'تنبيهات نفاد أو نقص المخزون',
                  'Low / Out-of-Stock Books',
                ),
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              if (summary.alertBooks.isEmpty)
                _ReportCard(
                  child: Text(
                    state.tr('لا توجد نواقص حالياً.', 'No stock alerts.'),
                    style: const TextStyle(
                      color: AppColors.success,
                      decoration: TextDecoration.none,
                    ),
                  ),
                )
              else
                _ReportCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < summary.alertBooks.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, color: AppColors.borderLight),
                        _AlertBookTile(
                          bookTitle: summary.alertBooks[i].title,
                          category: summary.alertBooks[i].category,
                          outOfStock: summary.alertBooks[i].outOfStock,
                          copies: summary.alertBooks[i].copies,
                          outLabel: state.tr('نفد', 'Out'),
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => SingleBookView(
                                bookId: summary.alertBooks[i].id,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class _AlertBookTile extends StatelessWidget {
  const _AlertBookTile({
    required this.bookTitle,
    required this.category,
    required this.outOfStock,
    required this.copies,
    required this.outLabel,
    required this.onTap,
  });

  final String bookTitle;
  final String category;
  final bool outOfStock;
  final int copies;
  final String outLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = outOfStock ? AppColors.danger : AppColors.warning;
    return ListTile(
      leading: Icon(
        outOfStock ? Icons.error_outline : Icons.warning_amber_rounded,
        color: accent,
      ),
      title: Text(
        bookTitle,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
      ),
      subtitle: Text(
        category,
        style: const TextStyle(
          color: AppColors.textMuted,
          decoration: TextDecoration.none,
        ),
      ),
      trailing: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          outOfStock ? outLabel : '$copies',
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      onTap: onTap,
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
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                decoration: TextDecoration.none,
              ),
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
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
