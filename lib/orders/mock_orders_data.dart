import 'package:flutter/material.dart';
import '../models/book_model.dart';
import 'notification_model.dart';
import 'order_model.dart';

class WalletTopUpRequest {
  final String id;
  final String borrowerName;
  final double amount;
  final DateTime createdAt;
  WalletTopUpStatus status;

  WalletTopUpRequest({
    required this.id,
    required this.borrowerName,
    required this.amount,
    required this.createdAt,
    this.status = WalletTopUpStatus.pending,
  });
}

class OrdersMockStore extends ChangeNotifier {
  OrdersMockStore._();
  static final OrdersMockStore instance = OrdersMockStore._();

  double walletBalance = 20.0;

  final List<WalletTopUpRequest> _topUpRequests = [];
  List<WalletTopUpRequest> get topUpRequests =>
      List.unmodifiable(_topUpRequests);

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

  String _daysLabel(int days) {
    if (days == 1) return 'يوم واحد';
    if (days == 2) return 'يومان';
    if (days >= 3 && days <= 10) return '$days أيام';
    return '$days يوماً';
  }

  final List<BookModel> sampleBooks = [
    BookModel(
      id: 'b1',
      titleAr: 'البرمجة النظيفة ببساطة',
      titleEn: 'Clean Programming Made Simple',
      authorAr: 'د. طارق منصور',
      authorEn: 'Dr. Tarek Mansour',
      categoryAr: 'برمجة',
      categoryEn: 'Programming',
      coverUrl: '',
      descriptionAr: 'دليل عملي لكتابة كود واضح وقابل للصيانة مع أمثلة تطبيقية.',
      descriptionEn: 'Practical guide to writing clean, maintainable code.',
      rentalPriceUsd: 2.5,
      availableCopies: 4,
      isFavorite: true,
    ),
    BookModel(
      id: 'b2',
      titleAr: 'أساسيات تصميم الواجهات',
      titleEn: 'UI Design Fundamentals',
      authorAr: 'سلمى الحسن',
      authorEn: 'Salma Al-Hassan',
      categoryAr: 'تصميم',
      categoryEn: 'Design',
      coverUrl: '',
      descriptionAr: 'قواعد الألوان والتباين والطباعة لبناء واجهات جذابة.',
      descriptionEn: 'Color, contrast, and typography rules for modern UI.',
      rentalPriceUsd: 2.0,
      availableCopies: 3,
    ),
    BookModel(
      id: 'b3',
      titleAr: 'معمارية الحواسيب والشبكات',
      titleEn: 'Computer & Network Architecture',
      authorAr: 'م. كريم النجار',
      authorEn: 'Eng. Kareem Al-Najjar',
      categoryAr: 'هندسة',
      categoryEn: 'Engineering',
      coverUrl: '',
      descriptionAr: 'شرح مبسط لبنية المعالجات والدوائر المنطقية والشبكات.',
      descriptionEn: 'Clear overview of processors, logic circuits, and networks.',
      rentalPriceUsd: 3.0,
      availableCopies: 2,
    ),
  ];

  final List<BorrowOrderModel> _orders = [
    BorrowOrderModel(
      id: 'ORD-101',
      borrowerName: 'أميرة',
      borrowerPhone: '0991234567',
      items: [
        BorrowedBookItem(
          book: BookModel(
            id: 'b1',
            titleAr: 'البرمجة النظيفة ببساطة',
            titleEn: 'Clean Programming Made Simple',
            authorAr: 'د. طارق منصور',
            authorEn: 'Dr. Tarek Mansour',
            categoryAr: 'برمجة',
            categoryEn: 'Programming',
            coverUrl: '',
            descriptionAr: 'دليل عملي لكتابة كود واضح.',
            descriptionEn: 'Practical guide to clean code.',
            rentalPriceUsd: 2.5,
            availableCopies: 4,
          ),
          returnDate: DateTime.now().add(const Duration(days: 3)),
        ),
      ],
      location: 'دمشق - المزة - بناء 14',
      paymentMethod: 'wallet',
      paymentDetails: 'محفظة التطبيق',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      orderStatus: OrderStatus.preparing,
      paymentStatus: PaymentStatus.paid,
    ),
    BorrowOrderModel(
      id: 'ORD-098',
      borrowerName: 'أميرة',
      borrowerPhone: '0991234567',
      items: [
        BorrowedBookItem(
          book: BookModel(
            id: 'b2',
            titleAr: 'أساسيات تصميم الواجهات',
            titleEn: 'UI Design Fundamentals',
            authorAr: 'سلمى الحسن',
            authorEn: 'Salma Al-Hassan',
            categoryAr: 'تصميم',
            categoryEn: 'Design',
            coverUrl: '',
            descriptionAr: 'قواعد الألوان والطباعة.',
            descriptionEn: 'Color and typography rules.',
            rentalPriceUsd: 2.0,
            availableCopies: 3,
          ),
          returnDate: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
      location: 'دمشق - المزة - بناء 14',
      paymentMethod: 'cash_on_delivery',
      paymentDetails: 'نقداً عند التسليم',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      orderStatus: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
      isArchived: true,
    ),
  ];

  final List<AppNotificationModel> _notifications = [
    AppNotificationModel(
      id: 'N-1',
      title: 'تذكير بموعد الإرجاع',
      body: 'متبقي 3 أيام لإرجاع كتاب "البرمجة النظيفة ببساطة".',
      targetRole: NotificationTargetRole.borrower,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    AppNotificationModel(
      id: 'N-2',
      title: 'طلب استعارة جديد',
      body: 'وصل طلب استعارة جديد برقم ORD-101 من أميرة.',
      targetRole: NotificationTargetRole.librarian,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  List<BorrowOrderModel> get activeOrders =>
      _orders.where((o) => !o.isArchived).toList();

  List<BorrowOrderModel> get archivedOrders =>
      _orders.where((o) => o.isArchived).toList();

  List<BorrowOrderModel> get allOrders => List.unmodifiable(_orders);

  List<AppNotificationModel> notificationsFor(NotificationTargetRole role) =>
      _notifications.where((n) => n.targetRole == role).toList();

  Future<void> addNotification(AppNotificationModel notification) async {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void requestWalletTopUp({
    required String borrowerName,
    required double amount,
  }) {
    final req = WalletTopUpRequest(
      id: 'TOP-${DateTime.now().millisecondsSinceEpoch}',
      borrowerName: borrowerName,
      amount: amount,
      createdAt: DateTime.now(),
      status: WalletTopUpStatus.pending,
    );
    _topUpRequests.insert(0, req);

    addNotification(
      AppNotificationModel(
        id: 'N-${DateTime.now().millisecondsSinceEpoch}',
        title: 'طلب شحن محفظة',
        body: 'طلب شحن بقيمة ${amount.toStringAsFixed(0)} عملة من $borrowerName بانتظار موافقة صاحب المكتبة.',
        targetRole: NotificationTargetRole.librarian,
        createdAt: DateTime.now(),
      ),
    );
  }

  void decideTopUpRequest(String requestId, bool approve) {
    final index = _topUpRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;

    final req = _topUpRequests[index];
    req.status = approve ? WalletTopUpStatus.approved : WalletTopUpStatus.rejected;

    if (approve) {
      walletBalance += req.amount;
    }

    addNotification(
      AppNotificationModel(
        id: 'N-${DateTime.now().millisecondsSinceEpoch}',
        title: approve ? 'تمت الموافقة على شحن المحفظة' : 'تم رفض طلب شحن المحفظة',
        body: approve
            ? 'تمت إضافة ${req.amount.toStringAsFixed(0)} عملة إلى محفظتك.'
            : 'تم رفض طلب الشحن بقيمة ${req.amount.toStringAsFixed(0)} عملة.',
        targetRole: NotificationTargetRole.borrower,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  bool tryDeductWallet(double amount) {
    if (walletBalance < amount) return false;
    walletBalance -= amount;
    notifyListeners();
    return true;
  }

  String _nextOrderId() {
    int maxNum = 103;
    for (final order in _orders) {
      final match = RegExp(r'ORD-(\d+)').firstMatch(order.id);
      if (match != null) {
        final n = int.tryParse(match.group(1) ?? '') ?? 0;
        if (n > maxNum) maxNum = n;
      }
    }
    return 'ORD-${maxNum + 1}';
  }

  Future<void> addOrder({
    required String borrowerName,
    required String borrowerPhone,
    required List<BorrowedBookItem> items,
    required String location,
    required String paymentMethod,
    required String paymentDetails,
  }) async {
    final newOrder = BorrowOrderModel(
      id: _nextOrderId(),
      borrowerName: borrowerName,
      borrowerPhone: borrowerPhone,
      items: items,
      location: location,
      paymentMethod: paymentMethod,
      paymentDetails: paymentDetails,
      createdAt: DateTime.now(),
      orderStatus: OrderStatus.preparing,
      paymentStatus: paymentMethod == 'wallet'
          ? PaymentStatus.paid
          : PaymentStatus.unpaid,
    );

    _orders.insert(0, newOrder);

    _notifications.insert(
      0,
      AppNotificationModel(
        id: 'N-${DateTime.now().millisecondsSinceEpoch}',
        title: 'طلب استعارة جديد',
        body: 'طلب جديد رقم ${newOrder.id} من $borrowerName (${items.length} كتاب).',
        targetRole: NotificationTargetRole.librarian,
        createdAt: DateTime.now(),
      ),
    );

    for (final item in items) {
      final remainingDays = item.rentalDays;
      final title = _bookTitle(item.book, isArabic: true);
      _notifications.insert(
        0,
        AppNotificationModel(
          id: 'N-${DateTime.now().millisecondsSinceEpoch}-${item.book.id}',
          title: 'مدة الإرجاع المتبقية',
          body: 'مدة الاستعارة المحددة لكتاب "$title" هي ${_daysLabel(remainingDays)}.',
          targetRole: NotificationTargetRole.borrower,
          createdAt: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  bool _shouldArchiveStatus(OrderStatus status) {
    final name = status.name.toLowerCase();
    return name == 'received' || name == 'delivered' || name == 'returned';
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    final currentOrder = _orders[index];
    final wasShipped = currentOrder.orderStatus == OrderStatus.shipped;

    if (newStatus == OrderStatus.shipped && !wasShipped) {
      for (final item in currentOrder.items) {
        final bookIndex = sampleBooks.indexWhere((b) => b.id == item.book.id);
        if (bookIndex != -1) {
          final currentBook = sampleBooks[bookIndex];
          final updatedCopies = (currentBook.availableCopies - item.quantity)
              .clamp(0, currentBook.availableCopies);
          sampleBooks[bookIndex] = currentBook.copyWith(
            availableCopies: updatedCopies,
          );
        }
      }
    }

    final shouldArchive = _shouldArchiveStatus(newStatus);
    _orders[index] = currentOrder.copyWith(
      orderStatus: newStatus,
      isArchived: shouldArchive ? true : false,
    );
    notifyListeners();
  }

  Future<void> updatePaymentStatus(
      String orderId,
      PaymentStatus newPaymentStatus,
      ) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    _orders[index] = _orders[index].copyWith(paymentStatus: newPaymentStatus);
    notifyListeners();
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }
}
