import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Below the products while some are on the bill: what they come to, and the
/// one next step.
class TotalBarWidget extends GetView<BillingViewModel> {
  final VoidCallback onNext;

  /// Kept free for a button that stands into this bar from below.
  final double bottomSpace;

  const TotalBarWidget({super.key, required this.onNext, this.bottomSpace = 0});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int count = controller.cart.length;
      if (count == 0) return const SizedBox.shrink();
      return Material(
        color: AppColors.inkColor,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h + bottomSpace),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CustomWidget.text(
                          Money.short(controller.totals.finalAmount),
                          fontSize: AppFontSize.amount,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.whiteColor,
                          tabular: true,
                        ),
                      ),
                      CustomWidget.text(
                        count == 1
                            ? '1 item'
                            : '@count items'.trParams({'count': '$count'}),
                        fontSize: AppFontSize.small,
                        color: AppColors.inkMutedColor,
                      ),
                    ],
                  ),
                ),
                12.0.w.sizeBoxFromWidth(),
                CustomWidget.customButton(
                  width: 170,
                  height: 50,
                  color: AppColors.turmericColor,
                  textColor: AppColors.inkColor,
                  btnText: 'Make bill',
                  icon: Icons.receipt_long_rounded,
                  callBack: () {
                    controller.removeUnFocusManager();
                    onNext();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
