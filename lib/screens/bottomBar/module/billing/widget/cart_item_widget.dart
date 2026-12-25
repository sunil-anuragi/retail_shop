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
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomWidget.text(
                  item.name,
                  fontWeight: FontWeight.w600,
                  // The pack size is at the end of the name.
                  maxLine: 3,
                ),
                2.0.h.sizeBoxFromHeight(),
                Wrap(
                  spacing: 8.w,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CustomWidget.text(
                      Money.format(item.amount),
                      fontWeight: FontWeight.w700,
                      tabular: true,
                    ),
                    CustomWidget.text(
                      '@amount per @unit'.trParams({
                        'amount': Money.short(item.unitPrice),
                        'unit': item.unitCode,
                      }),
                      fontSize: AppFontSize.small,
                      color: AppColors.mutedTextColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
          10.0.w.sizeBoxFromWidth(),
          Material(
            color: AppColors.whiteColor,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: const BorderSide(color: AppColors.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: (willRemove ? 'Remove item' : 'One less').tr,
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
                  onTap: () => CustomWidget.bottomSheet(QuantitySheet(item)),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 44,
                    ),
                    alignment: Alignment.center,
                    child: CustomWidget.text(
                      Quantity.format(item.quantityMilli),
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w700,
                      tabular: true,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'One more'.tr,
                  icon: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primaryColor,
                  ),
                  onPressed:
                      () => controller.setQuantity(
                        item,
                        item.quantityMilli + 1000,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Types a quantity, such as 0.350 kg of loose items.
class QuantitySheet extends StatefulWidget {
  final CartItem item;

  const QuantitySheet(this.item, {super.key});

  @override
  State<QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<QuantitySheet> {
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
          labelText: 'Quantity in @unit'.trParams({
            'unit': widget.item.unitCode,
          }),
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
