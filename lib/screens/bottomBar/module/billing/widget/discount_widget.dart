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
  final TextEditingController _pin = TextEditingController();
  String? _error;
  String? _pinError;
  bool _isSaving = false;

  double get _value => double.tryParse(_percent.text) ?? 0;

  /// Above the user's own limit, so somebody with a higher one must agree.
  bool get _needsPin => _value <= 100 && controller.isAboveLimit(_value);

  @override
  void dispose() {
    _percent.dispose();
    _reason.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    _error = null;
    _pinError = null;
    if (!_needsPin) {
      _error = controller.setDiscount(_value, _reason.text);
    } else if (_pin.text.length != 4) {
      _pinError = 'Enter the 4-digit PIN';
    } else {
      setState(() => _isSaving = true);
      _pinError = await controller.approveDiscount(
        _value,
        _reason.text,
        _pin.text,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);
      _pin.clear();
    }
    if (_formKey.currentState!.validate()) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final String limit = Quantity.format(
      (controller.catalog.discountLimit * 1000).round(),
    );
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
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
              helperText: 'You can give up to @percent%'.trParams({
                'percent': limit,
              }),
              textInputType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d{0,3}(\.\d{0,2})?'),
                ),
              ],
              onChange: (_) => setState(() {}),
              validator: (_) => _error,
            ),
            if (_needsPin) ...[
              14.0.h.sizeBoxFromHeight(),
              CustomWidget.customTextFormField(
                key: const Key('approval_pin'),
                controller: _pin,
                labelText: 'Manager or owner PIN',
                helperText:
                    'This is above your limit. A manager must enter their own PIN.',
                obscureText: true,
                maxLength: 4,
                textInputType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (_) => _pinError,
              ),
            ],
            14.0.h.sizeBoxFromHeight(),
            CustomWidget.customTextFormField(
              controller: _reason,
              labelText: 'Reason (optional)',
              maxLength: 255,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
            ),
            16.0.h.sizeBoxFromHeight(),
            CustomWidget.customButton(
              callBack: _save,
              btnText: _needsPin ? 'Approve discount' : 'Apply discount',
              isLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }
}
