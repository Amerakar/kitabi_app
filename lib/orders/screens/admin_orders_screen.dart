import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../mock_orders_data.dart';
import '../order_model.dart';
import 'notifications_screen.dart';
import '../notification_model.dart';


class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final OrdersMockStore _store = OrdersMockStore.instance;
  OrderStatus? _selectedFilter;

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

  List<BorrowOrderModel> get _filteredOrders {
    if (_selectedFilter == null) return _store.allOrders;
    return _store.allOrders.where((o) => o.orderStatus == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('إدارة الطلبيات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationsScreen(initialRole: NotificationTargetRole.librarian),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: _selectedFilter == null,
                  selectedColor: AppColors.primaryDark,
                  labelStyle: TextStyle(
                    color: _selectedFilter == null ? Colors.white : AppColors.textDark,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                ...OrderStatus.values.map((status) {
                  final isSelected = _selectedFilter == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status.arabicLabel),
                      selected: isSelected,
                      selectedColor: AppColors.primaryDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textDark,
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = status),
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredOrders.length,
              itemBuilder: (_, idx) {
                final order = _filteredOrders[idx];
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
                      Text(
                        'طلب #${order.id} • ${order.borrowerName} (${order.borrowerPhone})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الموقع: ${order.location} • الإجمالي: \$${order.totalAmount.toStringAsFixed(1)}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      ...order.items.map(
                            (item) => Text(
                          '• ${item.book.title} (الكمية المطلوبة: ${item.quantity})',
                          style: const TextStyle(color: AppColors.textDark, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<OrderStatus>(
                              value: order.orderStatus,
                              decoration: const InputDecoration(
                                labelText: 'حالة الطلب',
                                isDense: true,
                              ),
                              items: OrderStatus.values
                                  .map(
                                    (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.arabicLabel, style: const TextStyle(fontSize: 13)),
                                ),
                              )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  _store.updateOrderStatus(order.id, val);
                                  if (val == OrderStatus.shipped) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم تحديث الحالة إلى "تم الإرسال" وتعديل الكميات.'),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<PaymentStatus>(
                              value: order.paymentStatus,
                              decoration: const InputDecoration(
                                labelText: 'حالة الدفع',
                                isDense: true,
                              ),
                              items: PaymentStatus.values
                                  .map(
                                    (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.arabicLabel, style: const TextStyle(fontSize: 13)),
                                ),
                              )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  _store.updatePaymentStatus(order.id, val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}