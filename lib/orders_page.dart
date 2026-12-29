import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/order.dart';
import '../theme/app_colors.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key, this.showAppBar = false});

  /// Set true only when pushing OrdersView directly outside MainTabs.
  final bool showAppBar;

  void _applyUpdate(
    BuildContext context, {
    required int orderId,
    ShipmentState? shipment,
    BillState? bill,
  }) {
    final state = context.read<ShelfState>();
    final err = state.updateOrder(orderId, shipment: shipment, bill: bill);

    final deductedTrigger =
        shipment == ShipmentState.dispatched ||
            shipment == ShipmentState.delivered;

    final msg = err ??
        (deductedTrigger
            ? state.tr(
                'تم التحديث وخصم المخزون تلقائياً إن لم يُخصم سابقاً.',
                'Updated. Stock deducted automatically if not yet taken.',
              )
            : state.tr('تم تحديث الطلبية.', 'Order updated.'));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: err != null ? AppColors.danger : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final orders = state.filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              title: Text(state.tr('الطلبيات', 'Orders')),
            )
          : null,
      body: Material(
        color: AppColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chips = <Widget>[
                    ChoiceChip(
                      label: Text(state.tr('الكل', 'All')),
                      selected: state.orderFilter == null,
                      onSelected: (_) => state.setOrderFilter(null),
                    ),
                    ...ShipmentState.values.map(
                      (s) => ChoiceChip(
                        label: Text(state.shipmentLabel(s)),
                        selected: state.orderFilter == s,
                        onSelected: (_) => state.setOrderFilter(s),
                      ),
                    ),
                  ];

                  if (constraints.maxWidth >= 600) {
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
            Expanded(
              child: orders.isEmpty
                  ? Center(
                      child: Text(
                        state.tr('لا توجد طلبيات.', 'No orders found.'),
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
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
        ),
      ),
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
    final badgeColor = order.stockTaken ? AppColors.success : AppColors.primary;

    return Card(
      color: AppColors.cardSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.tr('طلبية', 'Order'),
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '#${order.id}',
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withAlpha(28),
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
                  ],
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    state.shortDate(order.createdOn),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  order.customerName,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    order.phone,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
                Text(
                  '${order.address}  •  ${order.payMethod}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const Divider(height: 22, color: AppColors.borderLight),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.bookName}  (×${item.count})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textDark),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        state.money(item.rowTotal),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final shipmentPicker = InputDecorator(
                  decoration: InputDecoration(
                    labelText: state.tr('حالة الطلبية', 'Order Status'),
                    filled: true,
                    fillColor: AppColors.background,
                    border: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ShipmentState>(
                      dropdownColor: AppColors.cardSurface,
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
                );

                final billPicker = InputDecorator(
                  decoration: InputDecoration(
                    labelText: state.tr('الدفع', 'Payment'),
                    filled: true,
                    fillColor: AppColors.background,
                    border: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<BillState>(
                      dropdownColor: AppColors.cardSurface,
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
                );

                if (constraints.maxWidth < 460) {
                  return Column(
                    children: [
                      shipmentPicker,
                      const SizedBox(height: 12),
                      billPicker,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: shipmentPicker),
                    const SizedBox(width: 12),
                    Expanded(child: billPicker),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${state.tr('الإجمالي', 'Total')}: ',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    state.money(order.totalCost),
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
