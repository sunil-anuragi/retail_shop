import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:get/get.dart';

class CustomerWidget extends StatelessWidget {
  final CustomerData customer;
  final VoidCallback onTap;

  const CustomerWidget({
    super.key,
    required this.customer,
    required this.onTap,
  });

  String get _credit =>
      customer.creditLimit == null
          ? 'No credit limit'
          : customer.creditLimit == 0
          ? 'No credit'
          : 'Credit up to @amount'.trParams({
            'amount': Money.short(customer.creditLimit!),
          });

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
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.text(
                      customer.name,
                      fontWeight: FontWeight.w600,
                      maxLine: 2,
                    ),
                    3.0.h.sizeBoxFromHeight(),
                    CustomWidget.text(
                      customer.phone ?? 'No phone number',
                      fontSize: AppFontSize.small,
                      color: AppColors.mutedTextColor,
                    ),
                  ],
                ),
              ),
              10.0.w.sizeBoxFromWidth(),
              CustomWidget.text(
                _credit,
                fontSize: AppFontSize.small,
                color: AppColors.mutedTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
