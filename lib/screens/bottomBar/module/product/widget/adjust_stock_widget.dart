import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/util/money.dart';

/// Corrects the stock of one product after a count, damage or loss.
class AdjustStockWidget extends StatefulWidget {
  final ProductData product;

  const AdjustStockWidget({super.key, required this.product});

  @override
  State<AdjustStockWidget> createState() => _AdjustStockWidgetState();
}

class _AdjustStockWidgetState extends State<AdjustStockWidget> {
  final ProductViewModel controller = Get.find();
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  bool _isAdding = false;

  @override
  void dispose() {
    _quantity.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProductData p = widget.product;
    return FormSheet(
      title: 'Fix stock',
      message: '@name has @quantity in the records.'.trParams({
        'name': p.name,
        'quantity': '${Quantity.format(p.stockMilli)} ${p.unitCode}',
      }),
      btnText: 'Save stock',
      onSave: () {
        final int milli = Quantity.parse(_quantity.text)!;
        return controller.adjustStock(
          p,
          _isAdding ? milli : -milli,
          _reason.text.trim(),
        );
      },
      children: [
        ChoiceField<bool>(
          label: 'Stock change',
          options: const [false, true],
          selected: _isAdding,
          nameOf: (v) => v ? 'Add' : 'Take away',
          onSelected: (v) => setState(() => _isAdding = v),
        ),
        QuantityField(
          key: const Key('adjust_quantity'),
          controller: _quantity,
          label: 'Quantity in @unit'.trParams({'unit': p.unitCode}),
          allowFractional: p.allowFractional,
        ),
        ReasonField(key: const Key('adjust_reason'), controller: _reason),
      ],
    );
  }
}
