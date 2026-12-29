import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/order.dart';

class ShelfSummary {
  const ShelfSummary({
    required this.ordersCount,
    required this.orderedCopies,
    required this.totalRevenue,
    required this.paidRevenue,
    required this.unpaidRevenue,
    required this.byShipment,
    required this.titlesCount,
    required this.totalStockCopies,
    required this.totalStockValue,
    required this.alertBooks,
  });

  final int ordersCount;
  final int orderedCopies;
  final double totalRevenue;
  final double paidRevenue;
  final double unpaidRevenue;
  final Map<ShipmentState, int> byShipment;
  final int titlesCount;
  final int totalStockCopies;
  final double totalStockValue;
  final List<ShelfBook> alertBooks;
}

class ShelfState extends ChangeNotifier {
  ShelfState() {
    _seed();
  }

  final List<ShelfBook> _books = [];
  final List<ShelfOrder> _orders = [];

  bool _isArabic = true;
  String _query = '';
  String? _categoryFilter;
  ShipmentState? _orderFilter;
  late DateTimeRange _range;

  bool get isArabic => _isArabic;
  TextDirection get direction =>
      _isArabic ? TextDirection.rtl : TextDirection.ltr;
  String get query => _query;
  String? get categoryFilter => _categoryFilter;
  ShipmentState? get orderFilter => _orderFilter;
  DateTimeRange get range => _range;

  String tr(String ar, String en) => _isArabic ? ar : en;

  String money(double amount) {
    final text = amount.round().toString();
    final out = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      out.write(text[i]);
      final left = text.length - i;
      if (left > 1 && left % 3 == 1) out.write(',');
    }
    return _isArabic ? '$out ل.س' : '$out SYP';
  }

  String shortDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String shipmentLabel(ShipmentState s) => switch (s) {
        ShipmentState.queued => tr('قيد التحضير', 'Preparing'),
        ShipmentState.dispatched => tr('تم الإرسال', 'Shipped'),
        ShipmentState.delivered => tr('تم الاستلام', 'Received'),
      };

  String billLabel(BillState b) => switch (b) {
        BillState.pending => tr('غير مدفوع', 'Unpaid'),
        BillState.settled => tr('مدفوع', 'Paid'),
      };

  void toggleLang() {
    _isArabic = !_isArabic;
    notifyListeners();
  }

  // ---- Books ----

  List<String> get categories {
    final list = _books
        .map((b) => b.category.trim())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return list;
  }

  List<ShelfBook> get filteredBooks {
    final q = _query.trim().toLowerCase();
    return _books.where((b) {
      final catOk = _categoryFilter == null || b.category == _categoryFilter;
      final textOk = q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q);
      return catOk && textOk;
    }).toList();
  }

  ShelfBook? bookById(int id) {
    for (final b in _books) {
      if (b.id == id) return b;
    }
    return null;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(String? cat) {
    _categoryFilter = cat;
    notifyListeners();
  }

  void saveBook(ShelfBook book) {
    if (book.id == 0) {
      final nextId = _books.isEmpty
          ? 1
          : _books.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;
      _books.insert(0, book.copyWith(id: nextId));
    } else {
      final idx = _books.indexWhere((b) => b.id == book.id);
      if (idx != -1) _books[idx] = book;
    }
    notifyListeners();
  }

  void removeBook(int id) {
    _books.removeWhere((b) => b.id == id);
    if (_categoryFilter != null && !categories.contains(_categoryFilter)) {
      _categoryFilter = null;
    }
    notifyListeners();
  }

  // ---- Orders ----

  List<ShelfOrder> get filteredOrders {
    final list = _orderFilter == null
        ? List<ShelfOrder>.from(_orders)
        : _orders.where((o) => o.shipment == _orderFilter).toList();
    return list..sort((a, b) => b.createdOn.compareTo(a.createdOn));
  }

  void setOrderFilter(ShipmentState? state) {
    _orderFilter = state;
    notifyListeners();
  }

  /// Updates an order's state/payment. Returns an error message on insufficient
  /// stock, or `null` on success. Aggregates duplicate bookIds in the same order
  /// and deducts stock once whether jumping to dispatched or delivered.
  String? updateOrder(
    int orderId, {
    ShipmentState? shipment,
    BillState? bill,
  }) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return tr('الطلبية غير موجودة.', 'Order not found.');

    final current = _orders[idx];
    final nextShipment = shipment ?? current.shipment;
    var deducted = current.stockTaken;

    final shouldDeduct = !current.stockTaken &&
        (nextShipment == ShipmentState.dispatched ||
            nextShipment == ShipmentState.delivered);

    if (shouldDeduct) {
      final requiredByBook = <int, int>{};
      final titleByBook = <int, String>{};
      for (final item in current.items) {
        requiredByBook[item.bookId] =
            (requiredByBook[item.bookId] ?? 0) + item.count;
        titleByBook[item.bookId] = item.bookName;
      }

      for (final entry in requiredByBook.entries) {
        final bIdx = _books.indexWhere((b) => b.id == entry.key);
        if (bIdx == -1 || _books[bIdx].copies < entry.value) {
          final name = titleByBook[entry.key] ?? '#${entry.key}';
          return tr(
            'المخزون غير كافٍ للكتاب "$name".',
            'Insufficient stock for "$name".',
          );
        }
      }

      for (final entry in requiredByBook.entries) {
        final bIdx = _books.indexWhere((b) => b.id == entry.key);
        final book = _books[bIdx];
        _books[bIdx] = book.copyWith(copies: book.copies - entry.value);
      }
      deducted = true;
    }

    _orders[idx] = current.copyWith(
      shipment: nextShipment,
      bill: bill ?? current.bill,
      stockTaken: deducted,
    );
    notifyListeners();
    return null;
  }

  // ---- Reports ----

  void setRange(DateTimeRange value) {
    _range = value;
    notifyListeners();
  }

  ShelfSummary buildSummary() {
    final start =
        DateTime(_range.start.year, _range.start.month, _range.start.day);
    final end = DateTime(
      _range.end.year,
      _range.end.month,
      _range.end.day,
      23,
      59,
      59,
      999,
    );

    final scoped = _orders
        .where((o) => !o.createdOn.isBefore(start) && !o.createdOn.isAfter(end))
        .toList();

    var copies = 0;
    var total = 0.0;
    var paid = 0.0;
    var unpaid = 0.0;
    final byShipment = {for (final s in ShipmentState.values) s: 0};

    for (final o in scoped) {
      copies += o.totalCopies;
      total += o.totalCost;
      if (o.bill == BillState.settled) {
        paid += o.totalCost;
      } else {
        unpaid += o.totalCost;
      }
      byShipment[o.shipment] = (byShipment[o.shipment] ?? 0) + 1;
    }

    final stockCopies = _books.fold(0, (sum, b) => sum + b.copies);
    final stockValue = _books.fold(0.0, (sum, b) => sum + b.inventoryValue);
    final alerts = _books.where((b) => b.outOfStock || b.lowStock).toList()
      ..sort((a, b) => a.copies.compareTo(b.copies));

    return ShelfSummary(
      ordersCount: scoped.length,
      orderedCopies: copies,
      totalRevenue: total,
      paidRevenue: paid,
      unpaidRevenue: unpaid,
      byShipment: byShipment,
      titlesCount: _books.length,
      totalStockCopies: stockCopies,
      totalStockValue: stockValue,
      alertBooks: alerts,
    );
  }

  // ---- Initial sample data ----

  void _seed() {
    final now = DateTime.now();
    _range = DateTimeRange(
      start: now.subtract(const Duration(days: 30)),
      end: now,
    );

    _books.addAll(const [
      ShelfBook(
        id: 1,
        title: 'Introduction to Algorithms (CLRS)',
        category: 'خوارزميات',
        author: 'Thomas H. Cormen',
        copies: 8,
        price: 55000,
        about: 'المرجع الأساسي في تصميم وتحليل الخوارزميات وبنى المعطيات.',
      ),
      ShelfBook(
        id: 2,
        title: 'Clean Code',
        category: 'هندسة برمجيات',
        author: 'Robert C. Martin',
        copies: 6,
        price: 45000,
        about: 'قواعد عملية لكتابة كود برمجي نظيف وسهل القراءة والصيانة.',
      ),
      ShelfBook(
        id: 3,
        title: 'Operating System Concepts',
        category: 'نظم تشغيل',
        author: 'Abraham Silberschatz',
        copies: 3,
        price: 50000,
        about: 'شرح شامل للعمليات والجدولة وإدارة الذاكرة ونظم الملفات.',
      ),
      ShelfBook(
        id: 4,
        title: 'Database System Concepts',
        category: 'قواعد بيانات',
        author: 'Henry F. Korth',
        copies: 7,
        price: 48000,
        about: 'أساسيات قواعد البيانات العلائقية ولغة SQL والتصميم والفهرسة.',
      ),
      ShelfBook(
        id: 5,
        title: 'Computer Networks',
        category: 'شبكات',
        author: 'Andrew S. Tanenbaum',
        copies: 0,
        price: 52000,
        about: 'دراسة طبقات الشبكة وبروتوكولات TCP/IP والتوجيه وأمن الشبكات.',
      ),
      ShelfBook(
        id: 6,
        title: 'Artificial Intelligence: A Modern Approach',
        category: 'ذكاء اصطناعي',
        author: 'Stuart Russell & Peter Norvig',
        copies: 2,
        price: 62000,
        about: 'مدخل متكامل للبحث والاستدلال والتعلّم الآلي والأنظمة الذكية.',
      ),
      ShelfBook(
        id: 7,
        title: 'Design Patterns',
        category: 'هندسة برمجيات',
        author: 'Erich Gamma et al.',
        copies: 5,
        price: 46000,
        about:
            'أنماط التصميم الكائنية الشهيرة وحلولها الهندسية القابلة لإعادة الاستخدام.',
      ),
      ShelfBook(
        id: 8,
        title: 'Flutter in Action',
        category: 'تطوير تطبيقات',
        author: 'Eric Windmill',
        copies: 4,
        price: 44000,
        about:
            'مرجع تطبيقي لبناء تطبيقات الويب والموبايل باستخدام Flutter وDart.',
      ),
    ]);

    _orders.addAll([
      ShelfOrder(
        id: 201,
        customerName: 'سارة الخطيب',
        phone: '0991122334',
        address: 'دمشق - المزة',
        payMethod: 'نقداً / Cash',
        shipment: ShipmentState.queued,
        bill: BillState.pending,
        stockTaken: false,
        createdOn: now.subtract(const Duration(days: 1)),
        items: [
          OrderItem(
            bookId: 2,
            bookName: 'Clean Code',
            count: 1,
            priceEach: 45000,
            returnBy: now.add(const Duration(days: 14)),
          ),
          OrderItem(
            bookId: 3,
            bookName: 'Operating System Concepts',
            count: 2,
            priceEach: 50000,
            returnBy: now.add(const Duration(days: 14)),
          ),
        ],
      ),
      ShelfOrder(
        id: 202,
        customerName: 'رامي حسن',
        phone: '0944556677',
        address: 'دمشق - البرامكة',
        payMethod: 'تحويل / Transfer',
        shipment: ShipmentState.dispatched,
        bill: BillState.settled,
        stockTaken: true,
        createdOn: now.subtract(const Duration(days: 5)),
        items: [
          OrderItem(
            bookId: 1,
            bookName: 'Introduction to Algorithms (CLRS)',
            count: 1,
            priceEach: 55000,
            returnBy: now.add(const Duration(days: 9)),
          ),
          OrderItem(
            bookId: 4,
            bookName: 'Database System Concepts',
            count: 1,
            priceEach: 48000,
            returnBy: now.add(const Duration(days: 9)),
          ),
        ],
      ),
      ShelfOrder(
        id: 203,
        customerName: 'لينا العلي',
        phone: '0933889900',
        address: 'دمشق - المالكي',
        payMethod: 'بطاقة / Card',
        shipment: ShipmentState.delivered,
        bill: BillState.settled,
        stockTaken: true,
        createdOn: now.subtract(const Duration(days: 12)),
        items: [
          OrderItem(
            bookId: 7,
            bookName: 'Design Patterns',
            count: 1,
            priceEach: 46000,
            returnBy: now.add(const Duration(days: 2)),
          ),
        ],
      ),
      ShelfOrder(
        id: 204,
        customerName: 'عمر سليمان',
        phone: '0988776655',
        address: 'دمشق - أبو رمانة',
        payMethod: 'نقداً / Cash',
        shipment: ShipmentState.queued,
        bill: BillState.pending,
        stockTaken: false,
        createdOn: now.subtract(const Duration(days: 2)),
        items: [
          OrderItem(
            bookId: 5,
            bookName: 'Computer Networks',
            count: 1,
            priceEach: 52000,
            returnBy: now.add(const Duration(days: 12)),
          ),
        ],
      ),
    ]);
  }
}
