import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/view/payment_view.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// The amount to collect, always in view while billing.
class TotalBarWidget extends GetView<BillingViewModel> {
  const TotalBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.inkColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Obx(() {
        final int count = controller.cart.length;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomWidget.text(
                    count == 1 ? '1 item' : '$count items',
                    fontSize: 13,
                    color: AppColors.inkMutedColor,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CustomWidget.text(
                      Money.short(controller.totals.finalAmount),
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.whiteColor,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ),
            12.0.w.sizeBoxFromWidth(),
            CustomWidget.customButton(
              width: 170,
              height: 52,
              color: AppColors.turmericColor,
              textColor: AppColors.inkColor,
              btnText: 'Take payment',
              callBack:
                  count == 0
                      ? null
                      : () {
                        controller.removeUnFocusManager();
                        controller.startPayment();
                        Get.toNamed(PaymentView.paymentView);
                      },
            ),
          ],
        );
      }),
    );
  }
}
