import 'package:flutter/material.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';

class ProductFormDialog extends StatefulWidget {
  final List<CategoryEntity> categories;
  final ProductEntity? productToEdit;
  final void Function(ProductEntity prod, int initialQty) onSave;

  const ProductFormDialog({
    super.key,
    required this.categories,
    this.productToEdit,
    required this.onSave,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _salePriceController;
  late final TextEditingController _surveyPriceController;
  late final TextEditingController _qtyController;
  late final TextEditingController _minQtyController;

  String? _selectedCategoryId;
  late bool _showToSurvey;

  bool get _isEdit => widget.productToEdit != null;

  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;
    _nameController = TextEditingController(text: p?.name ?? '');
    _purchasePriceController =
        TextEditingController(text: p != null ? '${p.purchasePrice}' : '');
    _salePriceController =
        TextEditingController(text: p != null ? '${p.salePrice}' : '');
    _surveyPriceController =
        TextEditingController(text: p != null ? '${p.surveyPrice}' : '0');
    _qtyController = TextEditingController(text: '0');
    _minQtyController =
        TextEditingController(text: p != null ? '${p.minQty}' : '5');
    _showToSurvey = p?.showToSurvey ?? false;

    if (p != null && widget.categories.any((c) => c.id == p.categoryId)) {
      _selectedCategoryId = p.categoryId;
    } else if (widget.categories.isNotEmpty) {
      _selectedCategoryId = widget.categories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchasePriceController.dispose();
    _salePriceController.dispose();
    _surveyPriceController.dispose();
    _qtyController.dispose();
    _minQtyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      return;
    }

    final prod = ProductEntity(
      id: widget.productToEdit?.id ?? '',
      categoryId: _selectedCategoryId!,
      name: _nameController.text.trim(),
      purchasePrice:
          double.tryParse(_purchasePriceController.text.trim()) ?? 0.0,
      salePrice: double.tryParse(_salePriceController.text.trim()) ?? 0.0,
      surveyPrice: _showToSurvey
          ? (double.tryParse(_surveyPriceController.text.trim()) ?? 0.0)
          : 0.0,
      minQty: int.tryParse(_minQtyController.text.trim()) ?? 5,
      showToSurvey: _showToSurvey,
      currentQuantity: widget.productToEdit?.currentQuantity ?? 0,
    );

    final initialQty =
        _isEdit ? 0 : (int.tryParse(_qtyController.text.trim()) ?? 0);
    widget.onSave(prod, initialQty);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'تعديل بيانات الصنف' : 'إضافة صنف جديد للمخزن'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'اسم الصنف'),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'يرجى إدخال اسم الصنف'
                      : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  items: widget.categories
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                  decoration: const InputDecoration(labelText: 'القسم'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasePriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration:
                            const InputDecoration(labelText: 'سعر الشراء'),
                        validator: (val) =>
                            (double.tryParse(val?.trim() ?? '') ?? -1) < 0
                                ? 'سعر غير صالح'
                                : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _salePriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration:
                            const InputDecoration(labelText: 'سعر البيع'),
                        validator: (val) =>
                            (double.tryParse(val?.trim() ?? '') ?? -1) < 0
                                ? 'سعر غير صالح'
                                : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (!_isEdit) ...[
                      Expanded(
                        child: TextFormField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'الرصيد الافتتاحي'),
                          validator: (val) =>
                              (int.tryParse(val?.trim() ?? '') ?? -1) < 0
                                  ? 'قيمة غير صالحة'
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: TextFormField(
                        controller: _minQtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'حد الطلب (التنبيه)'),
                        validator: (val) =>
                            (int.tryParse(val?.trim() ?? '') ?? -1) < 0
                                ? 'قيمة غير صالحة'
                                : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('إظهار للمعاين'),
                  value: _showToSurvey,
                  onChanged: (val) => setState(() => _showToSurvey = val),
                ),
                if (_showToSurvey)
                  TextFormField(
                    controller: _surveyPriceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'سعر المعاينة'),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(_isEdit ? 'حفظ التعديلات' : 'حفظ الصنف'),
        ),
      ],
    );
  }
}
