import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_item_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// "Add" at the bottom of a product card. Once the product is on the bill it
/// becomes minus, quantity and plus in the same place, so nothing jumps.
class CartControlWidget extends GetView<BillingViewModel> {
  static const double height = 36;

  final ProductData product;

  const CartControlWidget({super.key, required this.product});

  void _change(int milli) {
    final item = controller.cartItem(product.id);
    if (item != null) controller.setQuantity(item, milli);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int inCart = controller.quantityInCart(product.id);
      final bool isInCart = inCart > 0;
      return Material(
        color: isInCart ? AppColors.primaryLightColor : AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(height / 2),
          side:
              isInCart
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.primaryColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: isInCart ? _stepper(inCart) : _add(),
        ),
      );
    });
  }

  Widget _add() => Tooltip(
    message: 'Add to bill'.tr,
    child: InkWell(
      onTap: () => controller.addProduct(product),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_rounded,
            size: 18,
            color: AppColors.primaryColor,
          ),
          const SizedBox(width: 4),
          CustomWidget.text(
            'Add',
            fontSize: AppFontSize.small,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    ),
  );

  Widget _stepper(int inCart) {
    final bool willRemove = inCart <= 1000;
    return Row(
      children: [
        _step(
          willRemove ? Icons.delete_outline_rounded : Icons.remove_rounded,
          willRemove ? 'Remove item' : 'One less',
          background: AppColors.whiteColor,
          color: willRemove ? AppColors.dangerColor : AppColors.primaryColor,
          onTap: () => _change(willRemove ? 0 : inCart - 1000),
        ),
        Expanded(
          child: Semantics(
            button: true,
            hint: 'Type a quantity'.tr,
            child: InkWell(
              onTap: () {
                final item = controller.cartItem(product.id);
                if (item != null) CustomWidget.bottomSheet(QuantitySheet(item));
              },
              child: Center(
                child: FittedBox(
                  child: CustomWidget.text(
                    Quantity.format(inCart),
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w800,
                    tabular: true,
                  ),
                ),
              ),
            ),
          ),
        ),
        _step(
          Icons.add_rounded,
          'One more',
          background: AppColors.primaryColor,
          color: AppColors.whiteColor,
          onTap: () => _change(inCart + 1000),
        ),
      ],
    );
  }

  /// A round button of 28 that can be touched on 36.
  Widget _step(
    IconData icon,
    String tooltip, {
    required Color background,
    required Color color,
    required VoidCallback onTap,
  }) => Tooltip(
    message: tooltip.tr,
    child: InkResponse(
      onTap: onTap,
      child: SizedBox.square(
        dimension: height,
        child: Center(
          child: Ink(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    ),
  );
}
