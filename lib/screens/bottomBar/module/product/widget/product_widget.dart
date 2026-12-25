import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Product row used by the product list and the billing screen.
class ProductWidget extends StatelessWidget {
  final ProductData product;
  final VoidCallback onTap;

  /// Units of this product already in the bill, in thousandths.
  final int inCartMilli;
  final bool isShowAdd;

  const ProductWidget({
    super.key,
    required this.product,
    required this.onTap,
    this.inCartMilli = 0,
    this.isShowAdd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color:
              inCartMilli > 0 ? AppColors.primaryColor : AppColors.borderColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.text(
                      product.name,
                      fontWeight: FontWeight.w600,
                      maxLine: 2,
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
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    tabular: true,
                  ),
                  CustomWidget.text(
                    'per ${product.unitCode}',
                    fontSize: 12,
                    color: AppColors.mutedTextColor,
                  ),
                ],
              ),
              if (isShowAdd) ...[
                12.0.w.sizeBoxFromWidth(),
                Container(
                  constraints: BoxConstraints(minWidth: 36.r),
                  height: 36.r,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  decoration: BoxDecoration(
                    color:
                        inCartMilli > 0
                            ? AppColors.primaryColor
                            : AppColors.primaryLightColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child:
                      inCartMilli > 0
                          ? CustomWidget.text(
                            Quantity.format(inCartMilli),
                            fontWeight: FontWeight.w700,
                            color: AppColors.whiteColor,
                          )
                          : Icon(
                            Icons.add_rounded,
                            size: 20.r,
                            color: AppColors.primaryColor,
                            semanticLabel: 'Add to bill',
                          ),
                ),
              ],
            ],
          ),
        ),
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
        'Low: $left left',
        color: AppColors.pendingColor,
        background: AppColors.pendingBgColor,
      );
    }
    return CustomWidget.text(
      '$left in stock',
      fontSize: 12,
      color: AppColors.mutedTextColor,
    );
  }
}
