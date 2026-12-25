import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/validators.dart';

/// Adds a supplier, or edits the [SupplierData] passed as argument.
class SupplierFormView extends StatefulWidget {
  static const supplierFormView = '/supplierFormView';

  const SupplierFormView({super.key});

  @override
  State<SupplierFormView> createState() => _SupplierFormViewState();
}

class _SupplierFormViewState extends State<SupplierFormView> {
  final SupplierViewModel controller = Get.find();
  final SupplierData? _old = Get.arguments as SupplierData?;
  late final TextEditingController _name = TextEditingController(
    text: _old?.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: _old?.phone,
  );
  late final TextEditingController _gstin = TextEditingController(
    text: _old?.gstin,
  );
  late final TextEditingController _address = TextEditingController(
    text: _old?.address,
  );
  final TextEditingController _opening = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _phone, _gstin, _address, _opening]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final int opening = Money.parse(_opening.text) ?? 0;
    // Empty text goes as null, so a detail can also be removed.
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    controller.saveSupplier(_old?.id, {
      'name': _name.text.trim(),
      'phone': text(_phone),
      'gstin': text(_gstin)?.toUpperCase(),
      'address': text(_address),
      if (_old == null && opening > 0) 'opening_balance': opening,
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: _old == null ? 'Add supplier' : 'Edit supplier',
      btnText: _old == null ? 'Add supplier' : 'Save changes',
      controller: controller,
      onSave: _save,
      children: [
        CustomWidget.customTextFormField(
          key: const Key('supplier_name'),
          controller: _name,
          labelText: 'Name',
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
          validator: validateRequired('Enter the supplier name'),
        ),
        CustomWidget.customTextFormField(
          controller: _phone,
          labelText: 'Phone (optional)',
          maxLength: 20,
          textInputType: TextInputType.phone,
        ),
        CustomWidget.customTextFormField(
          controller: _gstin,
          labelText: 'GSTIN (optional)',
          maxLength: 15,
          textCapitalization: TextCapitalization.characters,
          validator: validateGstin,
        ),
        CustomWidget.customTextFormField(
          controller: _address,
          labelText: 'Address (optional)',
          maxLength: 1000,
          maxLines: 3,
          textInputType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
        ),
        if (_old == null)
          MoneyField(
            controller: _opening,
            label: 'Already owed (optional)',
            helperText: 'What the shop owes this supplier today',
            isRequired: false,
            allowZero: true,
          ),
      ],
    );
  }
}
