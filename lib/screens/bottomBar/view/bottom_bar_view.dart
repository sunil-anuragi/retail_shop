import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_drawer_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/view/billing_view.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/view/dashboard_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/view/product_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sales_view.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class BottomBarView extends GetView<BottomBarViewModel> {
  static const bottomBarView = '/bottomBarView';

  const BottomBarView({super.key});

  static const List<(String, IconData, IconData)> _tabs = [
    ('Home', Icons.storefront_outlined, Icons.storefront_rounded),
    ('Products', Icons.inventory_2_outlined, Icons.inventory_2_rounded),
    ('Bill', Icons.point_of_sale_outlined, Icons.point_of_sale_rounded),
    ('Sales', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    ('Customers', Icons.people_outline_rounded, Icons.people_rounded),
  ];

  static const List<Widget> _screens = [
    DashboardView(),
    ProductView(),
    BillingView(),
    SalesView(),
    CustomerView(),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    return Obx(() {
      final int index = controller.selectedIndex.value;
      return PopScope(
        // Back goes to Home first, then leaves the app.
        canPop: index == BottomBarViewModel.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.changeTab(BottomBarViewModel.home);
        },
        child: Scaffold(
          key: controller.scaffoldKey,
          drawer: const CustomDrawerWidget(),
          body: Row(
            children: [
              if (isWide) _rail(index),
              Expanded(child: _screens[index]),
            ],
          ),
          bottomNavigationBar: isWide ? null : _bar(index),
        ),
      );
    });
  }

  Widget _bar(int index) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderColor)),
      ),
      child: NavigationBar(
        height: 64,
        backgroundColor: AppColors.whiteColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primaryLightColor,
        selectedIndex: index,
        onDestinationSelected: controller.changeTab,
        destinations: [
          for (final (label, icon, activeIcon) in _tabs)
            NavigationDestination(
              icon: Icon(icon, color: AppColors.mutedTextColor),
              selectedIcon: Icon(activeIcon, color: AppColors.primaryColor),
              label: label.tr,
            ),
        ],
      ),
    );
  }

  Widget _rail(int index) {
    return NavigationRail(
      backgroundColor: AppColors.inkColor,
      indicatorColor: AppColors.primaryColor,
      labelType: NavigationRailLabelType.all,
      selectedIndex: index,
      onDestinationSelected: controller.changeTab,
      leading: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const Icon(
          Icons.receipt_long_rounded,
          size: 30,
          color: AppColors.turmericColor,
        ),
      ),
      destinations: [
        for (final (label, icon, activeIcon) in _tabs)
          NavigationRailDestination(
            padding: const EdgeInsets.symmetric(vertical: 4),
            icon: Icon(icon, color: AppColors.inkMutedColor),
            selectedIcon: Icon(activeIcon, color: AppColors.whiteColor),
            label: CustomWidget.text(
              label,
              fontSize: 12,
              color: AppColors.whiteColor,
            ),
          ),
      ],
    );
  }
}
