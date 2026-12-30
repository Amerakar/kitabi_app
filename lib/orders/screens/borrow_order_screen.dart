import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/book_model.dart';
import '../mock_orders_data.dart';
import '../notification_model.dart';
import '../order_model.dart';
import 'my_orders_screen.dart';

class BorrowOrderScreen extends StatefulWidget {
  final List<BookModel>? initialSelectedBooks;

  const BorrowOrderScreen({
    super.key,
    this.initialSelectedBooks,
  });

  @override
  State<BorrowOrderScreen> createState() => _BorrowOrderScreenState();
}

class _BorrowOrderScreenState extends State<BorrowOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _paymentDetailsController = TextEditingController();
  final _topUpAmountController = TextEditingController();

  final OrdersMockStore _store = OrdersMockStore.instance;
  final List<BorrowedBookItem> _selectedItems = [];

  PaymentMethod _selectedPaymentMethod = PaymentMethod.cashOnDelivery;
  WalletTopUpStatus? _lastTopUpStatus;

  @override
  void initState() {
    super.initState();
    final books = widget.initialSelectedBooks ??
        _store.sampleBooks.where((b) => b.isAvailable).take(2).toList();
    for (final book in books) {
      _selectedItems.add(
        BorrowedBookItem(
          book: book,
          returnDate: DateTime.now().add(const Duration(days: 5)),
        ),
      );
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _paymentDetailsController.dispose();
    _topUpAmountController.dispose();
    super.dispose();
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

  String _bookAuthor(dynamic book, {bool isArabic = true}) {
    if (book == null) return '';
    try {
      final dynamic value = book.author;
      if (value is Function) {
        return value(isArabic).toString();
      }
      return value.toString();
    } catch (_) {
      return book.toString();
    }
  }

  double _bookPrice(dynamic book) {
    if (book == null) return 0.0;
    try {
      return (book.rentalPrice as num).toDouble();
    } catch (_) {
      try {
        return (book.rentalPriceUsd as num).toDouble();
      } catch (_) {
        return 0.0;
      }
    }
  }

  Future<void> _pickReturnDate(int index) async {
    final now = DateTime.now();
    final initialDate = _selectedItems[index].returnDate.isAfter(now)
        ? _selectedItems[index].returnDate
        : now.add(const Duration(days: 1));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
    );

    if (picked != null) {
      setState(() {
        _selectedItems[index] = _selectedItems[index].copyWith(returnDate: picked);
      });
    }
  }

  void _addBookFromCatalog() {
    final available = _store.sampleBooks.where((b) => b.isAvailable).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      builder: (ctx) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: available.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, idx) {
            final book = available[idx];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: ListTile(
                title: Text(
                  _bookTitle(book, isArabic: true),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${_bookAuthor(book, isArabic: true)} • \$${_bookPrice(book).toStringAsFixed(1)}/day',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
                trailing: const Icon(Icons.add_circle, color: AppColors.primaryDark),
                onTap: () {
                  setState(() {
                    _selectedItems.add(
                      BorrowedBookItem(
                        book: book,
                        returnDate: DateTime.now().add(const Duration(days: 5)),
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
              ),
            );
          },
        );
      },
    );
  }

  double get _totalAmount =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.subtotal);

  Future<void> _requestWalletTopUp() async {
    final needed = (_totalAmount - _store.walletBalance).clamp(10.0, 500.0);
    _topUpAmountController.text = needed.toStringAsFixed(0);

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('طلب شحن محفظة التطبيق'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'رصيدك الحالي: ${_store.walletBalance.toStringAsFixed(0)} عملة',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _topUpAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'عدد العملات المطلوب شحنها',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'سيتم إرسال الطلب لصاحب المكتبة للموافقة قبل إضافة الرصيد.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(_topUpAmountController.text.trim()) ?? 0;
                Navigator.pop(ctx);
                if (amount <= 0) return;

                setState(() => _lastTopUpStatus = WalletTopUpStatus.pending);

                _store.requestWalletTopUp(
                  borrowerName: 'أميرة',
                  amount: amount,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إرسال طلب الشحن لصاحب المكتبة (بانتظار الموافقة).'),
                  ),
                );
              },
              child: const Text('إرسال الطلب'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitOrder() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة كتاب واحد على الأقل للطلبية.')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_selectedPaymentMethod == PaymentMethod.wallet) {
      final deducted = _store.tryDeductWallet(_totalAmount);
      if (!deducted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('رصيد المحفظة غير كافٍ. اطلب شحن من صاحب المكتبة أولاً.'),
          ),
        );
        await _requestWalletTopUp();
        return;
      }
      setState(() {});
    }

    await _store.addOrder(
      borrowerName: 'أميرة',
      borrowerPhone: '0991234567',
      items: List.of(_selectedItems),
      location: _locationController.text.trim(),
      paymentMethod: _selectedPaymentMethod.apiValue,
      paymentDetails: _paymentDetailsController.text.trim().isEmpty
          ? _selectedPaymentMethod.arabicLabel
          : _paymentDetailsController.text.trim(),
    );

    if (_selectedPaymentMethod == PaymentMethod.cashOnDelivery) {
      await _store.addNotification(
        AppNotificationModel(
          id: 'N-${DateTime.now().millisecondsSinceEpoch}',
          title: 'تأكيد الدفع عند الاستلام',
          body: 'تم تسجيل دفع طلب استعارة (عند الاستلام) بقيمة \$${_totalAmount.toStringAsFixed(1)}.',
          targetRole: NotificationTargetRole.librarian,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedPaymentMethod == PaymentMethod.cashOnDelivery
              ? 'تم إرسال الطلب وإرسال إشعار الدفع عند الاستلام.'
              : 'تم إرسال الطلب والخصم من محفظة التطبيق بنجاح.',
        ),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final walletBalance = _store.walletBalance;
    final hasEnoughWallet = walletBalance >= _totalAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('طلب استعارة'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _submitOrder,
              child: const Text(
                'تأكيد طلب الاستعارة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الكتب ومواعيد الإرجاع',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addBookFromCatalog,
                  icon: const Icon(Icons.add, color: AppColors.primaryDark),
                  label: const Text(
                    'إضافة كتاب',
                    style: TextStyle(color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_selectedItems.length, (index) {
              final item = _selectedItems[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _bookTitle(item.book, isArabic: true),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.favoriteRose),
                          onPressed: () {
                            setState(() {
                              _selectedItems.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '\$${_bookPrice(item.book).toStringAsFixed(1)}/day • ${item.rentalDays} days • Total: \$${item.subtotal.toStringAsFixed(1)}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _pickReturnDate(index),
                      icon: const Icon(Icons.calendar_today, size: 16, color: AppColors.primaryDark),
                      label: Text(
                        'موعد الإرجاع: ${_formatDate(item.returnDate)}',
                        style: const TextStyle(color: AppColors.textDark),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            const Text(
              'معلومات الموقع',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                hintText: 'أدخل العنوان / المدينة / موقع التسليم',
                filled: true,
                fillColor: AppColors.cardSurface,
                prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primaryDark),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
              ),
              validator: (val) =>
              (val == null || val.trim().isEmpty) ? 'معلومات الموقع مطلوبة' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'طريقة الدفع',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  RadioListTile<PaymentMethod>(
                    title: const Text('عند الاستلام'),
                    subtitle: const Text('يتم إرسال إشعار الدفع لصاحب المكتبة'),
                    value: PaymentMethod.cashOnDelivery,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPaymentMethod = val);
                    },
                  ),
                  const Divider(height: 1),
                  RadioListTile<PaymentMethod>(
                    title: const Text('من المحفظة (عملات التطبيق)'),
                    subtitle: Text(
                      'رصيدك: ${walletBalance.toStringAsFixed(0)} عملة'
                          '${_lastTopUpStatus == WalletTopUpStatus.pending ? ' • طلب شحن قيد الموافقة' : ''}',
                    ),
                    value: PaymentMethod.wallet,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPaymentMethod = val);
                    },
                  ),
                ],
              ),
            ),
            if (_selectedPaymentMethod == PaymentMethod.wallet && !hasEnoughWallet) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _requestWalletTopUp,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('طلب شحن المحفظة (بانتظار موافقة صاحب المكتبة)'),
              ),
            ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _paymentDetailsController,
              decoration: InputDecoration(
                hintText: 'ملاحظة إضافية للدفع (اختياري)',
                filled: true,
                fillColor: AppColors.cardSurface,
                prefixIcon: const Icon(Icons.payment, color: AppColors.primaryDark),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'المبلغ الإجمالي التقديري:',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '\$${_totalAmount.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
