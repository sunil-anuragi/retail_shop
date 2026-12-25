import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class SaleWidget extends StatelessWidget {
  final SaleData sale;
  final VoidCallback onTap;

  /// Only where a customer is not looking over the counter.
  final bool isProfitShown;

  const SaleWidget({
    super.key,
    required this.sale,
    required this.onTap,
    this.isProfitShown = false,
  });

  @override
  Widget build(BuildContext context) {
    final int? profit = isProfitShown ? sale.profit : null;
    final int count = sale.items.length;
    final String methods = sale.tenders
        .map((e) => e.method.label)
        .toSet()
        .join(' + ');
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
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      sale.isVoided
                          ? AppColors.dangerBgColor
                          : AppColors.primaryLightColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  sale.isVoided
                      ? Icons.block_rounded
                      : sale.tenders.firstOrNull?.method.icon ??
                          Icons.receipt_long_rounded,
                  size: 20,
                  color:
                      sale.isVoided
                          ? AppColors.dangerColor
                          : AppColors.primaryColor,
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.text(
                      sale.invoiceNumber ?? 'Not sent yet',
                      fontWeight: FontWeight.w700,
                      tabular: true,
                    ),
                    3.0.h.sizeBoxFromHeight(),
                    CustomWidget.text(
                      [
                        sale.customerName,
                        if (count == 1) '1 item'.tr,
                        if (count > 1)
                          '@count items'.trParams({'count': '$count'}),
                      ].map((e) => e.tr).join(', '),
                      fontSize: AppFontSize.small,
                      color: AppColors.mutedTextColor,
                      maxLine: 1,
                    ),
                    if (sale.createdAt != null)
                      CustomWidget.text(
                        showDate('dd MMM, hh:mm a', sale.createdAt!),
                        fontSize: AppFontSize.small,
                        color: AppColors.mutedTextColor,
                      ),
                  ],
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CustomWidget.text(
                    Money.short(sale.finalAmount),
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w700,
                    tabular: true,
                  ),
                  4.0.h.sizeBoxFromHeight(),
                  sale.isVoided
                      ? CustomWidget.statusChip(
                        'Void',
                        color: AppColors.dangerColor,
                        background: AppColors.dangerBgColor,
                      )
                      : CustomWidget.text(
                        methods,
                        fontSize: AppFontSize.small,
                        color: AppColors.mutedTextColor,
                      ),
                  if (profit != null)
                    CustomWidget.text(
                      (profit < 0 ? 'Loss @amount' : 'Profit @amount').trParams(
                        {'amount': Money.short(profit.abs())},
                      ),
                      fontSize: AppFontSize.small,
                      fontWeight: FontWeight.w600,
                      color:
                          profit < 0
                              ? AppColors.dangerColor
                              : AppColors.successColor,
                      tabular: true,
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
