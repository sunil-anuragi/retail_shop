import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class SaleWidget extends StatelessWidget {
  final SaleData sale;
  final VoidCallback onTap;

  const SaleWidget({super.key, required this.sale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String methods = sale.tenders
        .map((e) => e.method.label)
        .toSet()
        .join(' + ');
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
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
                      sale.customerName,
                      fontSize: 13,
                      color: AppColors.mutedTextColor,
                      maxLine: 1,
                    ),
                    if (sale.createdAt != null)
                      CustomWidget.text(
                        DateFormat('dd MMM, hh:mm a').format(sale.createdAt!),
                        fontSize: 13,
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
                    fontSize: 16,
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
                        fontSize: 13,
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
