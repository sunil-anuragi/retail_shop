import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/pending_banner_widget.dart';
import 'package:retail_shop/commonWidget/tender_split_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/widget/today_sales_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/sale_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

class DashboardView extends GetView<DashboardViewModel> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(
          () => CustomAppBar(
            title: controller.auth.authModel.value.shop?.name ?? 'Home',
            isShowDrawer: true,
          ),
        ),
      ),
      body: Column(
        children: [
          const PendingBannerWidget(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshAll,
              child: ListView(
                padding: EdgeInsets.all(16.r),
                children: [
                  const TodaySalesWidget(),
                  20.0.h.sizeBoxFromHeight(),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _payments(),
                              20.0.h.sizeBoxFromHeight(),
                              _recentBills(),
                            ],
                          ),
                        ),
                        24.0.w.sizeBoxFromWidth(),
                        Expanded(child: _lowStock()),
                      ],
                    )
                  else ...[
                    _payments(),
                    20.0.h.sizeBoxFromHeight(),
                    _lowStock(),
                    20.0.h.sizeBoxFromHeight(),
                    _recentBills(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _payments() {
    return Obx(() {
      if (controller.todaySales.value.data.isEmpty) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.sectionTitle('Payments today'),
          TenderSplitWidget(summary: controller.summary),
        ],
      );
    });
  }

  Widget _lowStock() {
    return Obx(() {
      final List<ProductData> items = controller.catalog.lowStock;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.sectionTitle(
            items.isEmpty ? 'Low stock' : 'Low stock (${items.length})',
          ),
          if (items.isEmpty)
            CustomWidget.text(
              controller.catalog.hasData
                  ? 'Every product is above its reorder level.'
                  : 'Stock levels are not loaded yet.',
              color: AppColors.mutedTextColor,
            ),
          for (final ProductData p in items.take(5))
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  Expanded(child: CustomWidget.text(p.name, maxLine: 1)),
                  10.0.w.sizeBoxFromWidth(),
                  StockLabel(product: p),
                ],
              ),
            ),
        ],
      );
    });
  }

  Widget _recentBills() {
    return Obx(() {
      final sales = controller.todaySales.value.data.take(5).toList();
      if (sales.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.sectionTitle('Latest bills'),
          for (final sale in sales)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: SaleWidget(
                sale: sale,
                onTap:
                    () => Get.toNamed(
                      SaleDetailView.saleDetailView,
                      arguments: sale,
                    ),
              ),
            ),
        ],
      );
    });
  }
}
