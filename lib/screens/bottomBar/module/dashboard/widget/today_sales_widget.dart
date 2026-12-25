import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Summary of the day, with the button to start the next bill.
class TodaySalesWidget extends GetView<DashboardViewModel> {
  const TodaySalesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryColor, AppColors.inkColor],
        ),
      ),
      child:
          isWide
              ? Row(
                children: [
                  Expanded(child: Obx(_amounts)),
                  24.0.w.sizeBoxFromWidth(),
                  _newBill(width: 200),
                ],
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(_amounts),
                  14.0.h.sizeBoxFromHeight(),
                  _newBill(),
                ],
              ),
    );
  }

  Widget _newBill({double? width}) => CustomWidget.customButton(
    color: AppColors.turmericColor,
    textColor: AppColors.inkColor,
    btnText: 'New bill',
    icon: Icons.add_rounded,
    height: 48,
    width: width,
    callBack:
        () => Get.find<BottomBarViewModel>().changeTab(
          BottomBarViewModel.billing,
        ),
  );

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
        CustomWidget.text('Sales today', color: AppColors.onPrimaryMutedColor),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: CustomWidget.text(
            isFirstLoad ? 'Loading' : Money.short(summary.total),
            fontSize: AppFontSize.display,
            fontWeight: FontWeight.w800,
            color: AppColors.whiteColor,
            tabular: true,
          ),
        ),
        12.0.h.sizeBoxFromHeight(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _figure('Bills', isFirstLoad ? '-' : '${summary.billCount}'),
            10.0.sizeBoxFromWidth(),
            _figure(
              'Average bill',
              isFirstLoad ? '-' : Money.short(summary.averageBill),
            ),
            10.0.sizeBoxFromWidth(),
            _figure(
              'Low stock',
              controller.catalog.hasData
                  ? '${controller.catalog.lowStock.length}'
                  : '-',
            ),
          ],
        ),
      ],
    );
  }

  Widget _figure(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: CustomWidget.text(
            value,
            fontSize: AppFontSize.title,
            fontWeight: FontWeight.w700,
            color: AppColors.whiteColor,
            tabular: true,
          ),
        ),
        CustomWidget.text(
          label,
          fontSize: AppFontSize.small,
          color: AppColors.onPrimaryMutedColor,
        ),
      ],
    ),
  );
}
