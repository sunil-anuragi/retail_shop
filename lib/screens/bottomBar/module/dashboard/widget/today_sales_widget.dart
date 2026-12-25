import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Today's takings, with the button to start the next bill.
class TodaySalesWidget extends GetView<DashboardViewModel> {
  const TodaySalesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: CustomWidget.customBoxDecoration(
        color: AppColors.inkColor,
        boxBorderColor: AppColors.inkColor,
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(_amounts),
          18.0.h.sizeBoxFromHeight(),
          CustomWidget.customButton(
            color: AppColors.turmericColor,
            textColor: AppColors.inkColor,
            btnText: 'New bill',
            icon: Icons.add_rounded,
            callBack:
                () => Get.find<BottomBarViewModel>().changeTab(
                  BottomBarViewModel.billing,
                ),
          ),
        ],
      ),
    );
  }

  Widget _amounts() {
    final status = controller.todaySales.value;
    if (status.isError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.text(
            status.errorMsg ?? 'Could not load',
            color: AppColors.whiteColor,
          ),
          TextButton(
            onPressed: controller.getTodaySales,
            child: CustomWidget.text(
              'Try again',
              fontWeight: FontWeight.w700,
              color: AppColors.turmericColor,
            ),
          ),
        ],
      );
    }
    final DaySummary summary = controller.summary;
    final bool isFirstLoad = status.isLoading && status.data.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomWidget.text('Sales today', color: AppColors.inkMutedColor),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: CustomWidget.text(
            isFirstLoad ? 'Loading' : Money.short(summary.total),
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: AppColors.whiteColor,
            tabular: true,
          ),
        ),
        4.0.h.sizeBoxFromHeight(),
        CustomWidget.text(
          isFirstLoad
              ? ' '
              : summary.billCount == 0
              ? 'No bills yet'
              : '${summary.billCount} bills, ${Money.short(summary.averageBill)} on average',
          color: AppColors.inkMutedColor,
        ),
      ],
    );
  }
}
