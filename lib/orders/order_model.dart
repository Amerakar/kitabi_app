import '../models/book_model.dart';

enum OrderStatus {
  preparing('قيد التحضير'),
  shipped('تم الإرسال'),
  received('مستلمة');

  final String arabicLabel;
  const OrderStatus(this.arabicLabel);
}

enum PaymentStatus {
  unpaid('غير مدفوع'),
  paid('مدفوع');

  final String arabicLabel;
  const PaymentStatus(this.arabicLabel);
}

enum PaymentMethod {
  cashOnDelivery, // عند الاستلام
  wallet,         // من المحفظة (عملات التطبيق)
}

enum WalletTopUpStatus {
  pending,  // بانتظار موافقة صاحب المكتبة
  approved, // تمت الموافقة والشحن
  rejected, // مرفوض
}

extension PaymentMethodX on PaymentMethod {
  String get apiValue =>
      this == PaymentMethod.wallet ? 'wallet' : 'cash_on_delivery';

  String get arabicLabel =>
      this == PaymentMethod.wallet ? 'من المحفظة' : 'عند الاستلام';

  static PaymentMethod fromApi(String? value) {
    if (value == 'wallet') return PaymentMethod.wallet;
    return PaymentMethod.cashOnDelivery;
  }
}

class BorrowedBookItem {
  final BookModel book;
  final DateTime returnDate;
  final int quantity;

  const BorrowedBookItem({
    required this.book,
    required this.returnDate,
    this.quantity = 1,
  });

  int get rentalDays {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(returnDate.year, returnDate.month, returnDate.day);
    final diff = end.difference(start).inDays;
    return diff <= 0 ? 1 : diff;
  }

  double get subtotal {
    final dynamic b = book;
    double price = 0.0;
    try {
      price = (b.rentalPrice as num).toDouble();
    } catch (_) {
      try {
        price = (b.rentalPriceUsd as num).toDouble();
      } catch (_) {
        price = 0.0;
      }
    }
    return price * rentalDays * quantity;
  }

  BorrowedBookItem copyWith({
    BookModel? book,
    DateTime? returnDate,
    int? quantity,
  }) {
    return BorrowedBookItem(
      book: book ?? this.book,
      returnDate: returnDate ?? this.returnDate,
      quantity: quantity ?? this.quantity,
    );
  }
}

class BorrowOrderModel {
  final String id;
  final String borrowerName;
  final String borrowerPhone;
  final List<BorrowedBookItem> items;
  final String location;
  final String paymentMethod;
  final String paymentDetails;
  final DateTime createdAt;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final bool isArchived;

  const BorrowOrderModel({
    required this.id,
    required this.borrowerName,
    required this.borrowerPhone,
    required this.items,
    required this.location,
    required this.paymentMethod,
    required this.paymentDetails,
    required this.createdAt,
    this.orderStatus = OrderStatus.preparing,
    this.paymentStatus = PaymentStatus.unpaid,
    this.isArchived = false,
  });

  double get totalAmount =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);

  BorrowOrderModel copyWith({
    String? id,
    String? borrowerName,
    String? borrowerPhone,
    List<BorrowedBookItem>? items,
    String? location,
    String? paymentMethod,
    String? paymentDetails,
    DateTime? createdAt,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    bool? isArchived,
  }) {
    return BorrowOrderModel(
      id: id ?? this.id,
      borrowerName: borrowerName ?? this.borrowerName,
      borrowerPhone: borrowerPhone ?? this.borrowerPhone,
      items: items ?? this.items,
      location: location ?? this.location,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentDetails: paymentDetails ?? this.paymentDetails,
      createdAt: createdAt ?? this.createdAt,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
