import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/validators.dart';

/// Adds a product, or edits the [ProductData] passed as argument.
class ProductFormView extends StatefulWidget {
  static const productFormView = '/productFormView';

  const ProductFormView({super.key});

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final ProductViewModel controller = Get.find();
  final ProductData? _old = Get.arguments as ProductData?;

  late final TextEditingController _name = _field(_old?.name);
  late final TextEditingController _sku = _field(_old?.sku);
  late final TextEditingController _hsn = _field(_old?.hsnSac);
  late final TextEditingController _price = _field(
    _old == null ? null : Money.input(_old.sellingPrice),
  );
  late final TextEditingController _cost = _field(
    _old?.purchaseCost == null ? null : Money.input(_old!.purchaseCost!),
  );
  late final TextEditingController _reorder = _field(
    _old == null ? null : Quantity.format(_old.reorderLevelMilli),
  );
  late final TextEditingController _stock = _field(null);
  late final TextEditingController _barcode = _field(null);
  final List<TextEditingController> _fields = [];

  late int? _categoryId = _old?.categoryId;
  late int? _unitId = _old?.unitId ?? controller.catalog.units.firstOrNull?.id;
  late int? _taxId = _old?.taxCategoryId;
  late bool _isActive = _old?.isActive ?? true;
  late final List<String> _barcodes = [...?_old?.barcodes];

  TextEditingController _field(String? text) {
    final TextEditingController c = TextEditingController(text: text);
    _fields.add(c);
    return c;
  }

  @override
  void dispose() {
    for (final TextEditingController c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _addBarcode(String text) {
    final String code = text.trim();
    if (code.isEmpty || _barcodes.contains(code)) return;
    setState(() => _barcodes.add(code));
    _barcode.clear();
  }

  Future<void> _scan() async {
    final dynamic code = await Get.toNamed(
      BarcodeScannerView.barcodeScannerView,
    );
    if (code is String && mounted) _addBarcode(code);
  }

  void _save() {
    // A code typed but not yet added would be lost.
    _addBarcode(_barcode.text);
    controller.saveProduct(_old?.id, {
      'name': _name.text.trim(),
      'sku': _sku.text.trim(),
      'category_id': _categoryId,
      'unit_id': _unitId,
      'tax_category_id': _taxId,
      'hsn_sac': _hsn.text.trim().isEmpty ? null : _hsn.text.trim(),
      'selling_price': Money.parse(_price.text),
      'purchase_cost': Money.parse(_cost.text) ?? 0,
      'reorder_level': (Quantity.parse(_reorder.text) ?? 0) / 1000,
      'is_active': _isActive,
      'barcodes': _barcodes,
      if (_old == null)
        'opening_stock': (Quantity.parse(_stock.text) ?? 0) / 1000,
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = controller.catalog;
    String? choose(int? v) => v == null ? 'Choose one' : null;
    return FormPageWidget(
      title: _old == null ? 'Add product' : 'Edit product',
      btnText: _old == null ? 'Add product' : 'Save changes',
      controller: controller,
      onSave: _save,
      children: [
        CustomWidget.customTextFormField(
          key: const Key('product_name'),
          controller: _name,
          labelText: 'Name',
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
          validator: validateRequired('Enter the product name'),
        ),
        CustomWidget.customTextFormField(
          key: const Key('product_sku'),
          controller: _sku,
          labelText: 'SKU',
          helperText: 'A short code of your own, different for every product',
          maxLength: 50,
          textCapitalization: TextCapitalization.characters,
          validator: validateRequired('Enter a SKU'),
        ),
        SelectField<int?>(
          label: 'Category',
          options: {
            null: 'No category',
            for (final c in catalog.categories) c.id: c.name,
          },
          selected: _categoryId,
          onSelected: (v) => _categoryId = v,
        ),
        MoneyField(
          key: const Key('product_price'),
          controller: _price,
          label:
              catalog.settings.priceMode == 'inclusive'
                  ? 'Selling price, with GST'
                  : 'Selling price, before GST',
          allowZero: true,
        ),
        MoneyField(
          key: const Key('product_cost'),
          controller: _cost,
          label: 'Cost, before GST',
          allowZero: true,
        ),
        SelectField<int>(
          label: 'GST rate',
          options: {for (final t in catalog.taxCategories) t.id: t.name},
          selected: _taxId,
          onSelected: (v) => _taxId = v,
          validator: choose,
        ),
        SelectField<int>(
          label: 'Sold by',
          options: {for (final u in catalog.units) u.id: u.name},
          selected: _unitId,
          onSelected: (v) => _unitId = v,
          validator: choose,
        ),
        CustomWidget.customTextFormField(
          controller: _hsn,
          labelText: 'HSN / SAC (optional)',
          maxLength: 20,
        ),
        if (_old == null)
          QuantityField(
            controller: _stock,
            label: 'Stock today (optional)',
            isRequired: false,
            allowZero: true,
          ),
        QuantityField(
          controller: _reorder,
          label: 'Reorder at (optional)',
          helperText: 'Shown as low stock from this quantity',
          isRequired: false,
          allowZero: true,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomWidget.customTextFormField(
              controller: _barcode,
              labelText: 'Barcode (optional)',
              maxLength: 100,
              textInputAction: TextInputAction.done,
              onSubmit: _addBarcode,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Scan barcode'.tr,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: _scan,
                  ),
                  IconButton(
                    tooltip: 'Add this barcode'.tr,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => _addBarcode(_barcode.text),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 8.w,
              children: [
                for (final String code in _barcodes)
                  InputChip(
                    label: CustomWidget.text(code),
                    deleteButtonTooltipMessage: 'Remove barcode',
                    onDeleted: () => setState(() => _barcodes.remove(code)),
                  ),
              ],
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: CustomWidget.text('On sale', fontWeight: FontWeight.w600),
          subtitle: CustomWidget.text(
            'Off hides it from billing. Its history stays.',
            fontSize: AppFontSize.small,
            color: AppColors.mutedTextColor,
          ),
          value: _isActive,
          onChanged: (v) => setState(() => _isActive = v),
        ),
      ],
    );
  }
}
