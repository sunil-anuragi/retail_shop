import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_control_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_image_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Product in a grid. It gets a violet edge while it is on the bill, and its
/// quantity can be changed on the card.
class ProductCardWidget extends GetView<BillingViewModel> {
  final ProductData product;
  final VoidCallback onTap;

  /// Off while billing, where stock is only said when it is low.
  final bool isStockShown;

  const ProductCardWidget({
    super.key,
    required this.product,
    required this.onTap,
    this.isStockShown = true,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool isInCart = controller.quantityInCart(product.id) > 0;
      return Material(
        color: AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(
            width: isInCart ? 2 : 1,
            color: isInCart ? AppColors.primaryColor : AppColors.borderColor,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImageWidget(product: product, height: 54.r),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(7.w, 6.h, 7.w, 7.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomWidget.text(
                        product.name,
                        fontSize: AppFontSize.small,
                        fontWeight: FontWeight.w600,
                        // The pack size is at the end of the name.
                        maxLine: 4,
                      ),
                      2.0.h.sizeBoxFromHeight(),
                      ProductPrice(product: product),
                      if (isStockShown || product.isLowStock) ...[
                        2.0.h.sizeBoxFromHeight(),
                        StockLabel(product: product),
                      ],
                      if (product.isActive) ...[
                        // Buttons line up across a row of cards.
                        const Spacer(),
                        6.0.h.sizeBoxFromHeight(),
                        CartControlWidget(product: product),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
