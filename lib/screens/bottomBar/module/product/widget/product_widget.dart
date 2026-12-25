import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_image_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:get/get.dart';

/// Product row used by the product pickers.
class ProductWidget extends StatelessWidget {
  final ProductData product;
  final VoidCallback onTap;

  const ProductWidget({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: ProductImageWidget(
                  product: product,
                  height: 44.r,
                  width: 44.r,
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.text(
                      product.name,
                      fontWeight: FontWeight.w600,
                      // The pack size is at the end of the name.
                      maxLine: 3,
                    ),
                    4.0.h.sizeBoxFromHeight(),
                    StockLabel(product: product),
                  ],
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CustomWidget.text(
                    Money.short(product.sellingPrice),
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w700,
                    tabular: true,
                  ),
                  CustomWidget.text(
                    'per @unit'.trParams({'unit': product.unitCode}),
                    fontSize: AppFontSize.small,
                    color: AppColors.mutedTextColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Price with its unit on one line, made smaller if it does not fit.
class ProductPrice extends StatelessWidget {
  final ProductData product;

  const ProductPrice({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          CustomWidget.text(
            Money.short(product.sellingPrice),
            fontSize: AppFontSize.body,
            fontWeight: FontWeight.w800,
            tabular: true,
          ),
          CustomWidget.text(
            ' / ${product.unitCode}',
            fontSize: AppFontSize.small,
            color: AppColors.mutedTextColor,
          ),
        ],
      ),
    );
  }
}

class StockLabel extends StatelessWidget {
  final ProductData product;

  const StockLabel({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final String left =
        '${Quantity.format(product.stockMilli)} ${product.unitCode}';
    if (product.isOutOfStock) {
      return CustomWidget.statusChip(
        'Out of stock',
        color: AppColors.dangerColor,
        background: AppColors.dangerBgColor,
      );
    }
    if (product.isLowStock) {
      return CustomWidget.statusChip(
        'Low: @quantity left'.trParams({'quantity': left}),
        color: AppColors.pendingColor,
        background: AppColors.pendingBgColor,
      );
    }
    return CustomWidget.text(
      '@quantity in stock'.trParams({'quantity': left}),
      fontSize: AppFontSize.small,
      color: AppColors.mutedTextColor,
    );
  }
}
