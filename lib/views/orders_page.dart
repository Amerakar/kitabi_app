import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/order.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  void _applyUpdate(
    BuildContext context, {
    required int orderId,
    ShipmentState? shipment,
    BillState? bill,
  }) {
    final state = context.read<ShelfState>();
    final err = state.updateOrder(orderId, shipment: shipment, bill: bill);

    final msg = err ??
        (shipment == ShipmentState.dispatched
            ? state.tr(
                'تم التحديث وخصم المخزون تلقائياً إن لم يُخصم سابقاً.',
                'Updated. Stock deducted automatically if not yet taken.',
              )
            : state.tr('تم تحديث الطلبية.', 'Order updated.'));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: err != null ? Colors.red.shade700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final orders = state.filteredOrders;

    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(state.tr('الكل', 'All')),
                  selected: state.orderFilter == null,
                  onSelected: (_) => state.setOrderFilter(null),
                ),
              ),
              ...ShipmentState.values.map(
                (s) => Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(state.shipmentLabel(s)),
                    selected: state.orderFilter == s,
                    onSelected: (_) => state.setOrderFilter(s),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Text(
                    state.tr('لا توجد طلبيات.', 'No orders found.'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final order = orders[i];
                    return _OrderCard(
                      order: order,
                      state: state,
                      onShipment: (next) => _applyUpdate(
                        context,
                        orderId: order.id,
                        shipment: next,
                      ),
                      onBill: (next) => _applyUpdate(
                        context,
                        orderId: order.id,
                        bill: next,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.state,
    required this.onShipment,
    required this.onBill,
  });

  final ShelfOrder order;
  final ShelfState state;
  final ValueChanged<ShipmentState> onShipment;
  final ValueChanged<BillState> onBill;

  @override
  Widget build(BuildContext context) {
    final badgeColor = order.stockTaken
        ? Colors.green.shade700
        : Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${state.tr('طلبية', 'Order')} #${order.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.stockTaken
                        ? state.tr('خُصم المخزون', 'Stock Deducted')
                        : state.tr('لم يُخصم بعد', 'Not Deducted'),
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  state.shortDate(order.createdOn),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.customerName}  •  ${order.phone}',
              style: TextStyle(color: Colors.grey.shade800),
            ),
            Text(
              '${order.address}  •  ${order.payMethod}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const Divider(height: 20),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.bookName} × ${item.count}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      state.money(item.rowTotal),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: state.tr('حالة الطلبية', 'Order Status'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ShipmentState>(
                        isExpanded: true,
                        value: order.shipment,
                        items: ShipmentState.values
                            .map(
                              (s) => DropdownMenuItem<ShipmentState>(
                                value: s,
                                child: Text(state.shipmentLabel(s)),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null && v != order.shipment) onShipment(v);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: state.tr('الدفع', 'Payment'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<BillState>(
                        isExpanded: true,
                        value: order.bill,
                        items: BillState.values
                            .map(
                              (b) => DropdownMenuItem<BillState>(
                                value: b,
                                child: Text(state.billLabel(b)),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null && v != order.bill) onBill(v);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '${state.tr('الإجمالي', 'Total')}: ${state.money(order.totalCost)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
