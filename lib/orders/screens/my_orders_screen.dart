import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/book_model.dart';
import '../mock_orders_data.dart';
import '../order_model.dart';
import 'borrow_order_screen.dart';
import 'notifications_screen.dart';
import '../notification_model.dart';

class MyOrdersScreen extends StatefulWidget {
  final bool allowAdminOverride;

  const MyOrdersScreen({
    super.key,
    this.allowAdminOverride = false,
  });

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final OrdersMockStore _store = OrdersMockStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_refresh);
  }

  @override
  void dispose() {
    _store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _bookTitle(dynamic book, {bool isArabic = true}) {
    if (book == null) return '';
    if (book is BookModel) {
      return isArabic ? book.titleAr : book.titleEn;
    }
    try {
      final dynamic value = book.title;
      if (value is Function) {
        return value(isArabic).toString();
      }
      return value.toString();
    } catch (_) {
      return book.toString();
    }
  }

  String _paymentMethodLabel(dynamic method) {
    if (method == null) return '';
    try {
      final label = method.arabicLabel;
      if (label != null) return label.toString();
    } catch (_) {}
    final normalized = method.toString().toLowerCase();
    if (normalized.contains('wallet')) return 'من المحفظة';
    if (normalized.contains('cash')) return 'عند الاستلام';
    return method.toString();
  }

  Future<void> _confirmReceipt(BorrowOrderModel order) async {
    await _store.updateOrderStatus(order.id, OrderStatus.received);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم تأكيد استلام الطلب #${order.id} ونقله إلى الأرشيف.')),
    );
  }

  Widget _buildOrderCard(BorrowOrderModel order, {required bool isArchive}) {
    final bool canConfirmReceipt =
        !isArchive && order.orderStatus == OrderStatus.shipped;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'ORD #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.badgeSoftGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.orderStatus.arabicLabel,
                  style: const TextStyle(
                    color: AppColors.availableGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${_bookTitle(item.book, isArabic: true)} (إرجاع: ${_formatDate(item.returnDate)})',
                style: const TextStyle(color: AppColors.textDark, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الموقع: ${order.location}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${_paymentMethodLabel(order.paymentMethod)} (${order.paymentStatus.arabicLabel}) • \$${order.totalAmount.toStringAsFixed(1)}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          if (canConfirmReceipt) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _confirmReceipt(order),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('تأكيد الاستلام'),
              ),
            ),
          ] else if (widget.allowAdminOverride) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'تغيير حالة الطلب:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<OrderStatus>(
                    isExpanded: true,
                    initialValue: order.orderStatus,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: OrderStatus.values
                        .map(
                          (st) => DropdownMenuItem(
                            value: st,
                            child: Text(st.arabicLabel, style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) async {
                      if (val != null) {
                        await _store.updateOrderStatus(order.id, val);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _store.activeOrders;
    final archived = _store.archivedOrders;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text('طلباتي والأرشيف'),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(
                    role: NotificationTargetRole.borrower,
                  ),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'الطلبات الحالية'),
              Tab(text: 'الأرشيف'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BorrowOrderScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const Text('طلب جديد'),
        ),
        body: TabBarView(
          children: [
            active.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد طلبات حالية.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: active.length,
                    itemBuilder: (_, i) => _buildOrderCard(active[i], isArchive: false),
                  ),
            archived.isEmpty
                ? const Center(
                    child: Text(
                      'الأرشيف فارغ حالياً.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: archived.length,
                    itemBuilder: (_, i) => _buildOrderCard(archived[i], isArchive: true),
                  ),
          ],
        ),
      ),
    );
  }
}