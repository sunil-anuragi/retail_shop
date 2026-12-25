import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/pending_banner_widget.dart';
import 'package:retail_shop/commonWidget/tender_split_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/widget/menu_grid_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/widget/today_sales_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/sale_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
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
            isShowLogo: !isWide,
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
                  16.0.h.sizeBoxFromHeight(),
                  const MenuGridWidget(),
                  16.0.h.sizeBoxFromHeight(),
                  _blocks(isWide),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blocks(bool isWide) {
    if (!isWide) {
      return Column(
        children: [
          _payments(),
          _lowStock(),
          20.0.h.sizeBoxFromHeight(),
          _recentBills(),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: [_payments(), _lowStock()])),
        24.0.w.sizeBoxFromWidth(),
        Expanded(child: _recentBills()),
      ],
    );
  }

  Widget _payments() {
    return Obx(() {
      if (controller.todaySales.value.data.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: CustomWidget.section(
          children: [
            CustomWidget.sectionTitle('Payments today'),
            TenderSplitWidget(summary: controller.summary),
          ],
        ),
      );
    });
  }

  Widget _lowStock() {
    return Obx(() {
      final List<ProductData> items = controller.catalog.lowStock;
      if (items.isEmpty) return const SizedBox.shrink();
      return CustomWidget.section(
        children: [
          CustomWidget.sectionTitle(
            'Low stock (@count)'.trParams({'count': '${items.length}'}),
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
          CustomWidget.sectionTitle(
            'Latest bills',
            trailing: TextButton(
              onPressed:
                  () => Get.find<BottomBarViewModel>().changeTab(
                    BottomBarViewModel.sales,
                  ),
              child: CustomWidget.text(
                'See all',
                fontWeight: FontWeight.w700,
                color: AppColors.primaryColor,
              ),
            ),
          ),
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
