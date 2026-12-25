import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class DiscountWidget extends StatefulWidget {
  const DiscountWidget({super.key});

  @override
  State<DiscountWidget> createState() => _DiscountWidgetState();
}

class _DiscountWidgetState extends State<DiscountWidget> {
  final BillingViewModel controller = Get.find();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _percent = TextEditingController(
    text:
        controller.discountPercent.value == 0
            ? ''
            : Quantity.format(
              (controller.discountPercent.value * 1000).round(),
            ),
  );
  late final TextEditingController _reason = TextEditingController(
    text: controller.discountReason.value,
  );
  String? _error;

  @override
  void dispose() {
    _percent.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    _error = controller.setDiscount(
      double.tryParse(_percent.text) ?? 0,
      _reason.text,
    );
    if (_formKey.currentState!.validate()) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final String limit = Quantity.format(
      (controller.catalog.discountLimit * 1000).round(),
    );
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.sectionTitle('Bill discount'),
          8.0.h.sizeBoxFromHeight(),
          CustomWidget.customTextFormField(
            key: const Key('discount_field'),
            controller: _percent,
            autofocus: true,
            labelText: 'Discount %',
            helperText: 'You can give up to $limit%',
            textInputType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d{0,3}(\.\d{0,2})?'),
              ),
            ],
            validator: (_) => _error,
          ),
          14.0.h.sizeBoxFromHeight(),
          CustomWidget.customTextFormField(
            controller: _reason,
            labelText: 'Reason (optional)',
            maxLength: 255,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
          ),
          16.0.h.sizeBoxFromHeight(),
          CustomWidget.customButton(callBack: _save, btnText: 'Apply discount'),
        ],
      ),
    );
  }
}
