import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';

class EditBookView extends StatefulWidget {
  const EditBookView({super.key, this.existing});

  final ShelfBook? existing;

  @override
  State<EditBookView> createState() => _EditBookViewState();
}

class _EditBookViewState extends State<EditBookView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _category;
  late final TextEditingController _author;
  late final TextEditingController _copies;
  late final TextEditingController _price;
  late final TextEditingController _about;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _title = TextEditingController(text: b?.title ?? '');
    _category = TextEditingController(text: b?.category ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _copies = TextEditingController(text: b == null ? '' : '${b.copies}');
    _price = TextEditingController(
      text: b == null
          ? ''
          : (b.price == b.price.roundToDouble()
              ? b.price.toStringAsFixed(0)
              : b.price.toString()),
    );
    _about = TextEditingController(text: b?.about ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _author.dispose();
    _copies.dispose();
    _price.dispose();
    _about.dispose();
    super.dispose();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final state = context.read<ShelfState>();
    state.saveBook(
      ShelfBook(
        id: widget.existing?.id ?? 0,
        title: _title.text.trim(),
        category: _category.text.trim(),
        author: _author.text.trim(),
        copies: int.parse(_copies.text.trim()),
        price: double.parse(_price.text.trim()),
        about: _about.text.trim(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.tr('تم حفظ الكتاب.', 'Book saved.'))),
    );
    Navigator.of(context).pop();
  }

  String? _notEmpty(String? val, String msg) =>
      val == null || val.trim().isEmpty ? msg : null;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    final editing = widget.existing != null;
    final reqMsg = state.tr('هذا الحقل مطلوب', 'Required field');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        title: Text(
          editing
              ? state.tr('تعديل كتاب', 'Edit Book')
              : state.tr('إضافة كتاب', 'Add Book'),
        ),
      ),
      body: Material(
        color: AppColors.background,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                color: AppColors.cardSurface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.borderLight),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _title,
                          decoration: InputDecoration(
                            labelText: state.tr('اسم الكتاب', 'Title'),
                          ),
                          validator: (v) => _notEmpty(v, reqMsg),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _category,
                          decoration: InputDecoration(
                            labelText: state.tr('التصنيف', 'Category'),
                          ),
                          validator: (v) => _notEmpty(v, reqMsg),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _author,
                          decoration: InputDecoration(
                            labelText: state.tr('المؤلف', 'Author'),
                          ),
                          validator: (v) => _notEmpty(v, reqMsg),
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final qtyField = TextFormField(
                              controller: _copies,
                              textDirection: TextDirection.ltr,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: state.tr('الكمية', 'Quantity'),
                              ),
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                if (n == null || n < 0) {
                                  return state.tr(
                                    'عدد صحيح >= 0',
                                    'Integer >= 0',
                                  );
                                }
                                return null;
                              },
                            );

                            final priceField = TextFormField(
                              controller: _price,
                              textDirection: TextDirection.ltr,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: state.tr('السعر', 'Price'),
                              ),
                              validator: (v) {
                                final n = double.tryParse((v ?? '').trim());
                                if (n == null || n <= 0) {
                                  return state.tr('سعر أكبر من 0', 'Price > 0');
                                }
                                return null;
                              },
                            );

                            if (constraints.maxWidth < 420) {
                              return Column(
                                children: [
                                  qtyField,
                                  const SizedBox(height: 14),
                                  priceField,
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(child: qtyField),
                                const SizedBox(width: 12),
                                Expanded(child: priceField),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _about,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: state.tr('الوصف', 'Description'),
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => _notEmpty(v, reqMsg),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 46,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _save,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(state.tr('حفظ', 'Save')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
