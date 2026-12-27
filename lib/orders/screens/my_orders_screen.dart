import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../mock_orders_data.dart';
import '../order_model.dart';
import 'borrow_order_screen.dart';
import 'notifications_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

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

  Widget _buildOrderCard(BorrowOrderModel order) {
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
              Text(
                'طلب #${order.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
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
                '• ${item.book.title} (إرجاع: ${_formatDate(item.returnDate)})',
                style: const TextStyle(color: AppColors.textDark, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الموقع: ${order.location}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          Text(
            'الدفع: ${order.paymentMethod} (${order.paymentStatus.arabicLabel}) • الإجمالي: \$${order.totalAmount.toStringAsFixed(1)}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'تغيير حالة الطلب:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<OrderStatus>(
                  value: order.orderStatus,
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
                  onChanged: (val) {
                    if (val != null) {
                      _store.updateOrderStatus(order.id, val);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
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
            _store.activeOrders.isEmpty
                ? const Center(
              child: Text('لا توجد طلبات حالية.', style: TextStyle(color: AppColors.textMuted)),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _store.activeOrders.length,
              itemBuilder: (_, i) => _buildOrderCard(_store.activeOrders[i]),
            ),
            _store.archivedOrders.isEmpty
                ? const Center(
              child: Text('الأرشيف فارغ حالياً.', style: TextStyle(color: AppColors.textMuted)),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _store.archivedOrders.length,
              itemBuilder: (_, i) => _buildOrderCard(_store.archivedOrders[i]),
            ),
          ],
        ),
      ),
    );
  }
}