import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class CartItemWidget extends GetView<BillingViewModel> {
  final CartItem item;

  const CartItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // Under 1 kg, minus takes the item off the bill.
    final bool willRemove = item.quantityMilli <= 1000;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomWidget.text(
                  item.name,
                  fontWeight: FontWeight.w600,
                  maxLine: 2,
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              CustomWidget.text(
                Money.format(item.amount),
                fontWeight: FontWeight.w700,
                tabular: true,
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CustomWidget.text(
                  '${Money.format(item.unitPrice)} per ${item.unitCode}',
                  fontSize: 13,
                  color: AppColors.mutedTextColor,
                  maxLine: 1,
                ),
              ),
              IconButton(
                tooltip: willRemove ? 'Remove item' : 'One less',
                icon: Icon(
                  willRemove
                      ? Icons.delete_outline_rounded
                      : Icons.remove_rounded,
                  color:
                      willRemove
                          ? AppColors.dangerColor
                          : AppColors.primaryColor,
                ),
                onPressed:
                    () => controller.setQuantity(
                      item,
                      willRemove ? 0 : item.quantityMilli - 1000,
                    ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8.r),
                onTap: () => CustomWidget.bottomSheet(_QuantityForm(item)),
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 52,
                    minHeight: 44,
                  ),
                  alignment: Alignment.center,
                  child: CustomWidget.text(
                    Quantity.format(item.quantityMilli),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    tabular: true,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'One more',
                icon: const Icon(
                  Icons.add_rounded,
                  color: AppColors.primaryColor,
                ),
                onPressed:
                    () =>
                        controller.setQuantity(item, item.quantityMilli + 1000),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityForm extends StatefulWidget {
  final CartItem item;

  const _QuantityForm(this.item);

  @override
  State<_QuantityForm> createState() => _QuantityFormState();
}

class _QuantityFormState extends State<_QuantityForm> {
  late final TextEditingController _text = TextEditingController(
      text: Quantity.format(widget.item.quantityMilli),
    )
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: Quantity.format(widget.item.quantityMilli).length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final int? quantity = Quantity.parse(_text.text);
    if (quantity == null) return;
    if (Get.find<BillingViewModel>().setQuantity(widget.item, quantity)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        12.0.h.sizeBoxFromHeight(),
        CustomWidget.sectionTitle(widget.item.name),
        8.0.h.sizeBoxFromHeight(),
        CustomWidget.customTextFormField(
          key: const Key('quantity_field'),
          controller: _text,
          autofocus: true,
          labelText: 'Quantity in ${widget.item.unitCode}',
          textInputType: TextInputType.numberWithOptions(
            decimal: widget.item.allowFractional,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(
                widget.item.allowFractional
                    ? r'^\d{0,6}(\.\d{0,3})?'
                    : r'^\d{0,6}',
              ),
            ),
          ],
          textInputAction: TextInputAction.done,
          onSubmit: (_) => _save(),
        ),
        16.0.h.sizeBoxFromHeight(),
        CustomWidget.customButton(callBack: _save, btnText: 'Set quantity'),
      ],
    );
  }
}
