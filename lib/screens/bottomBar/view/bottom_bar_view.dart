import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/brand_logo_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/view/billing_view.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/more/view/more_view.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/view/dashboard_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/view/product_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sales_view.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/bottomBar/widget/bottom_nav_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

class BottomBarView extends GetView<BottomBarViewModel> {
  static const bottomBarView = '/bottomBarView';

  const BottomBarView({super.key});

  static const List<NavTab> _tabs = [
    ('Home', Icons.storefront_outlined, Icons.storefront_rounded),
    ('Products', Icons.inventory_2_outlined, Icons.inventory_2_rounded),
    ('New bill', Icons.add_rounded, Icons.add_rounded),
    ('Sales', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    ('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
  ];

  static const List<Widget> _screens = [
    DashboardView(),
    ProductView(),
    BillingView(),
    SalesView(),
    MoreView(),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    // The button would otherwise float above the keyboard.
    final bool isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Obx(() {
      final int index = controller.selectedIndex.value;
      final BillingViewModel billing = Get.find();
      // Nothing may change the bill while it is being posted: it is cleared
      // when that is done.
      final bool isSaving = billing.isSaving.value;
      final bool hasBar = !isWide && index != BottomBarViewModel.billing;
      return PopScope(
        // Back closes the open bill, then goes to Home, then leaves the app.
        canPop: index == BottomBarViewModel.home && !isSaving,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || isSaving) return;
          if (!isWide &&
              index == BottomBarViewModel.billing &&
              billing.isBillShown.value) {
            billing.isBillShown.value = false;
          } else {
            controller.changeTab(BottomBarViewModel.home);
          }
        },
        child: AbsorbPointer(
          absorbing: isSaving,
          child: Scaffold(
            body: Row(
              children: [
                if (isWide) _rail(index),
                Expanded(child: _screens[index]),
              ],
            ),
            bottomNavigationBar:
                hasBar
                    ? BottomNavWidget(
                      tabs: _tabs,
                      selectedIndex: index,
                      raisedIndex: BottomBarViewModel.billing,
                      onSelected: controller.changeTab,
                    )
                    : null,
            floatingActionButton: NewBillButton(
              isShown: hasBar && !isTyping,
              icon: _tabs[BottomBarViewModel.billing].$3,
              onTap: () => controller.changeTab(BottomBarViewModel.billing),
            ),
            floatingActionButtonLocation: const NewBillButtonLocation(),
            floatingActionButtonAnimator:
                FloatingActionButtonAnimator.noAnimation,
          ),
        ),
      );
    });
  }

  /// Billing is what the app is for, so its tab stands out from the others.
  Widget _billIcon(IconData icon) {
    return Container(
      width: 56,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.turmericColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: AppColors.inkColor),
    );
  }

  Widget _rail(int index) {
    return NavigationRail(
      scrollable: true,
      backgroundColor: AppColors.inkColor,
      indicatorColor: AppColors.primaryColor,
      labelType: NavigationRailLabelType.all,
      selectedIndex: index,
      onDestinationSelected: controller.changeTab,
      leading: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const BrandMark(size: 40),
      ),
      destinations: [
        for (final (label, icon, activeIcon) in _tabs)
          NavigationRailDestination(
            padding: const EdgeInsets.symmetric(vertical: 4),
            icon:
                label == 'New bill'
                    ? _billIcon(activeIcon)
                    : Icon(icon, color: AppColors.inkMutedColor),
            selectedIcon: Icon(activeIcon, color: AppColors.whiteColor),
            label: CustomWidget.text(
              label,
              fontSize: AppFontSize.caption,
              color: AppColors.whiteColor,
            ),
          ),
      ],
    );
  }
}
