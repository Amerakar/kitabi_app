import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/book_model.dart';
import '../mock_orders_data.dart';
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

  final OrdersMockStore _store = OrdersMockStore.instance;
  final List<BorrowedBookItem> _selectedItems = [];
  String _selectedPaymentMethod = 'دفع عند الاستلام';

  final List<String> _paymentMethods = const [
    'دفع عند الاستلام',
    'بطاقة إلكترونية',
    'محفظة إلكترونية',
  ];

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
    super.dispose();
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
    final available =
    _store.sampleBooks.where((b) => b.isAvailable).toList();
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
                  book.title,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${book.author} • \$${book.rentalPrice.toStringAsFixed(1)}/يوم',
                  style: const TextStyle(color: AppColors.textMuted),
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

  void _submitOrder() {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة كتاب واحد على الأقل للطلبية.')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    _store.addOrder(
      borrowerName: 'أميرة',
      borrowerPhone: '0991234567',
      items: List.of(_selectedItems),
      location: _locationController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
      paymentDetails: _paymentDetailsController.text.trim().isEmpty
          ? _selectedPaymentMethod
          : _paymentDetailsController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال طلب الاستعارة بنجاح.')),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('طلب استعارة'),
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
                            item.book.title,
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
                    Text(
                      '\$${item.book.rentalPrice.toStringAsFixed(1)}/يوم • ${item.rentalDays} أيام • الإجمالي: \$${item.subtotal.toStringAsFixed(1)}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _pickReturnDate(index),
                      icon: const Icon(Icons.calendar_today, size: 16, color: AppColors.primary),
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
                prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primary),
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
              'معلومات الدفع',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedPaymentMethod,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.cardSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
              ),
              items: _paymentMethods
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedPaymentMethod = val);
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _paymentDetailsController,
              decoration: InputDecoration(
                hintText: 'تفاصيل الدفع (رقم البطاقة أو مرجع الدفع)',
                filled: true,
                fillColor: AppColors.cardSurface,
                prefixIcon: const Icon(Icons.payment, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
              ),
              validator: (val) {
                if (_selectedPaymentMethod != 'دفع عند الاستلام' &&
                    (val == null || val.trim().isEmpty)) {
                  return 'يرجى إدخال تفاصيل الدفع';
                }
                return null;
              },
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
                  Text(
                    '\$${_totalAmount.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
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
          ],
        ),
      ),
    );
  }
}