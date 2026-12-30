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
  int _navIndex = 0;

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

  String _bookTitle(dynamic book, {bool isArabic = true}) {
    if (book == null) return '';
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
    if (method == null) return 'عند الاستلام';
    try {
      final label = method.arabicLabel;
      if (label != null) return label.toString();
    } catch (_) {}
    final normalized = method.toString().toLowerCase();
    if (normalized.contains('wallet')) return 'من المحفظة';
    return 'عند الاستلام';
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ChoiceChip(
            showCheckmark: false,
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
                showCheckmark: false,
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
    );
  }

  Widget _buildMobileList(List<BorrowOrderModel> orders) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: orders.length,
      itemBuilder: (_, idx) {
        final order = orders[idx];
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
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'ORD #${order.id} • ${order.borrowerName} (${order.borrowerPhone})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'الموقع: ${order.location} • الدفع: ${_paymentMethodLabel(order.paymentMethod)}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'Total: \$${order.totalAmount.toStringAsFixed(1)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              const SizedBox(height: 6),
              ...order.items.map(
                    (item) => Text(
                  '• ${_bookTitle(item.book, isArabic: true)} (الكمية المطلوبة: ${item.quantity})',
                  style: const TextStyle(color: AppColors.textDark, fontSize: 13),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<OrderStatus>(
                      isExpanded: true,
                      initialValue: order.orderStatus,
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
                      onChanged: (val) async {
                        if (val != null) {
                          await _store.updateOrderStatus(order.id, val);
                          if (!mounted) return;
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
                      isExpanded: true,
                      initialValue: order.paymentStatus,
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
                      onChanged: (val) async {
                        if (val != null) {
                          await _store.updatePaymentStatus(order.id, val);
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
    );
  }

  Widget _buildWebTable(List<BorrowOrderModel> orders) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.cardSurface),
          columns: const [
            DataColumn(label: Text('الطلب')),
            DataColumn(label: Text('المستعير')),
            DataColumn(label: Text('الكتب')),
            DataColumn(label: Text('الإجمالي')),
            DataColumn(label: Text('طريقة الدفع')),
            DataColumn(label: Text('حالة الطلب')),
            DataColumn(label: Text('حالة الدفع')),
          ],
          rows: orders.map((order) {
            final booksText = order.items
                .map((i) => '${_bookTitle(i.book, isArabic: true)} (${i.quantity})')
                .join('، ');
            return DataRow(
              cells: [
                DataCell(
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('#${order.id}'),
                  ),
                ),
                DataCell(Text('${order.borrowerName}\n${order.borrowerPhone}')),
                DataCell(
                  SizedBox(
                    width: 220,
                    child: Text(booksText, overflow: TextOverflow.ellipsis),
                  ),
                ),
                DataCell(
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('\$${order.totalAmount.toStringAsFixed(1)}'),
                  ),
                ),
                DataCell(Text(_paymentMethodLabel(order.paymentMethod))),
                DataCell(
                  DropdownButton<OrderStatus>(
                    value: order.orderStatus,
                    underline: const SizedBox.shrink(),
                    items: OrderStatus.values
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.arabicLabel)))
                        .toList(),
                    onChanged: (val) async {
                      if (val != null) {
                        await _store.updateOrderStatus(order.id, val);
                        if (!mounted) return;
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
                DataCell(
                  DropdownButton<PaymentStatus>(
                    value: order.paymentStatus,
                    underline: const SizedBox.shrink(),
                    items: PaymentStatus.values
                        .map((p) => DropdownMenuItem(value: p, child: Text(p.arabicLabel)))
                        .toList(),
                    onChanged: (val) async {
                      if (val != null) {
                        await _store.updatePaymentStatus(order.id, val);
                      }
                    },
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWeb = constraints.maxWidth >= 600;

        final appBar = AppBar(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          centerTitle: !isWeb,
          title: Text(isWeb ? 'لوحة تحكم الأدمن — الطلبيات' : 'إدارة الطلبيات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(
                    role: NotificationTargetRole.librarian,
                    allowRoleSwitch: true,
                  ),
                ),
              ),
            ),
          ],
        );

        if (!isWeb) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBar,
            body: Column(
              children: [
                _buildFilterChips(),
                Expanded(child: _buildMobileList(orders)),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBar,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _navIndex,
                onDestinationSelected: (i) => setState(() => _navIndex = i),
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long),
                    label: Text('الطلبيات'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: Text('الكتب'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart),
                    label: Text('التقارير'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _navIndex == 0
                    ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilterChips(),
                    Expanded(child: _buildWebTable(orders)),
                  ],
                )
                    : Center(
                  child: Text(
                    _navIndex == 1
                        ? 'قسم الكتب (موجود في فرع feature/admin-books-reports)'
                        : 'قسم التقارير (موجود في فرع feature/admin-books-reports)',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
