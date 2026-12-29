enum ShipmentState { queued, dispatched, delivered }

enum BillState { pending, settled }

class OrderItem {
  const OrderItem({
    required this.bookId,
    required this.bookName,
    required this.count,
    required this.priceEach,
    required this.returnBy,
  });

  final int bookId;
  final String bookName;
  final int count;
  final double priceEach;
  final DateTime returnBy;

  double get rowTotal => count * priceEach;

  factory OrderItem.fromJson(Map<String, dynamic> data) => OrderItem(
        bookId: (data['book_id'] as num).toInt(),
        bookName: (data['book_title'] ?? '').toString(),
        count: (data['quantity'] as num).toInt(),
        priceEach: (data['unit_price'] as num).toDouble(),
        returnBy: DateTime.parse(data['return_date'].toString()),
      );

  Map<String, dynamic> toJson() => {
        'book_id': bookId,
        'book_title': bookName,
        'quantity': count,
        'unit_price': priceEach,
        'return_date': returnBy.toIso8601String(),
      };
}

class ShelfOrder {
  const ShelfOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.payMethod,
    required this.items,
    required this.shipment,
    required this.bill,
    required this.stockTaken,
    required this.createdOn,
  });

  final int id;
  final String customerName;
  final String phone;
  final String address;
  final String payMethod;
  final List<OrderItem> items;
  final ShipmentState shipment;
  final BillState bill;
  final bool stockTaken;
  final DateTime createdOn;

  double get totalCost => items.fold(0.0, (sum, row) => sum + row.rowTotal);
  int get totalCopies => items.fold(0, (sum, row) => sum + row.count);

  factory ShelfOrder.fromJson(Map<String, dynamic> data) {
    final raw = (data['items'] as List<dynamic>? ?? []);
    return ShelfOrder(
      id: (data['id'] as num).toInt(),
      customerName: (data['borrower_name'] ?? '').toString(),
      phone: (data['borrower_phone'] ?? '').toString(),
      address: (data['location'] ?? '').toString(),
      payMethod: (data['payment_method'] ?? 'cash').toString(),
      items: raw
          .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      shipment: ShipmentState.values.firstWhere(
        (s) => s.name == data['order_status'],
        orElse: () => ShipmentState.queued,
      ),
      bill: data['payment_status'] == 'settled' ||
              data['payment_status'] == 'paid'
          ? BillState.settled
          : BillState.pending,
      stockTaken: data['stock_deducted'] == true || data['stock_deducted'] == 1,
      createdOn: DateTime.parse(data['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'borrower_name': customerName,
        'borrower_phone': phone,
        'location': address,
        'payment_method': payMethod,
        'items': items.map((e) => e.toJson()).toList(),
        'order_status': shipment.name,
        'payment_status': bill.name,
        'stock_deducted': stockTaken,
        'created_at': createdOn.toIso8601String(),
      };

  ShelfOrder copyWith({
    ShipmentState? shipment,
    BillState? bill,
    bool? stockTaken,
  }) =>
      ShelfOrder(
        id: id,
        customerName: customerName,
        phone: phone,
        address: address,
        payMethod: payMethod,
        items: items,
        shipment: shipment ?? this.shipment,
        bill: bill ?? this.bill,
        stockTaken: stockTaken ?? this.stockTaken,
        createdOn: createdOn,
      );
}
