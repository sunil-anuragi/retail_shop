import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/grid_row_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_panel_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/held_bills_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/payment_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/product_tile_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/total_bar_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/category_filter_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class BillingView extends GetView<BillingViewModel> {
  const BillingView({super.key});

  void _scan() {
    controller.removeUnFocusManager();
    final OnScan onScan = controller.addByCode;
    Get.toNamed(BarcodeScannerView.barcodeScannerView, arguments: onScan);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    return Obx(() => _screen(isWide));
  }

  Future<void> _clear() async {
    final bool ok = await CustomWidget.confirmDialog(
      title: 'Clear this bill?',
      message: 'All items on the bill are removed.',
      confirmText: 'Clear bill',
      isDestructive: true,
    );
    if (ok) controller.clearBill();
  }

  Widget _screen(bool isWide) {
    final bool isBillOpen = controller.isBillShown.value && !isWide;
    return Scaffold(
      appBar: CustomAppBar(
        title: isBillOpen ? 'Bill' : 'New bill',
        // On a phone the tabs are hidden here, to leave room for the bill.
        onBack:
            isWide
                ? null
                : isBillOpen
                ? () => controller.isBillShown.value = false
                : () => Get.find<BottomBarViewModel>().changeTab(
                  BottomBarViewModel.home,
                ),
        actions: [
          if (controller.heldBills.isNotEmpty)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.whiteColor,
              ),
              onPressed:
                  () => CustomWidget.bottomSheet(const HeldBillsWidget()),
              icon: const Icon(Icons.pause_circle_outline_rounded),
              label: CustomWidget.text(
                '@count on hold'.trParams({
                  'count': '${controller.heldBills.length}',
                }),
                fontWeight: FontWeight.w600,
                color: AppColors.whiteColor,
              ),
            ),
          if (controller.cart.isNotEmpty) _menu(),
        ],
      ),
      body:
          isWide
              ? _wide()
              : isBillOpen
              ? _bill()
              : Column(
                children: [
                  Expanded(child: _products()),
                  TotalBarWidget(
                    onNext: () => controller.isBillShown.value = true,
                  ),
                ],
              ),
    );
  }

  Widget _menu() => PopupMenuButton<VoidCallback>(
    tooltip: 'More'.tr,
    onSelected: (action) => action(),
    itemBuilder:
        (_) => [
          PopupMenuItem(
            value: controller.holdBill,
            child: CustomWidget.text('Hold bill'),
          ),
          PopupMenuItem(
            value: _clear,
            child: CustomWidget.text(
              'Clear bill',
              color: AppColors.dangerColor,
            ),
          ),
        ],
  );

  Widget _bill() => const Column(
    children: [Expanded(child: CartPanelWidget()), CompleteSaleWidget()],
  );

  Widget _wide() {
    return Row(
      children: [
        Expanded(flex: 3, child: _products()),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 2,
          child: ColoredBox(color: AppColors.whiteColor, child: _bill()),
        ),
      ],
    );
  }

  Widget _products() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
          child: Obx(
            () => CustomWidget.customTextFormField(
              key: const Key('billing_search'),
              controller: controller.searchController,
              focusNode: controller.searchFocus,
              hintText: 'Search or scan a product',
              textInputAction: TextInputAction.search,
              onChange: (v) => controller.search.value = v,
              onSubmit: (_) => controller.submitSearch(),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon:
                  controller.search.value.isEmpty
                      ? IconButton(
                        tooltip: 'Scan barcode'.tr,
                        color: AppColors.primaryColor,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        onPressed: _scan,
                      )
                      : IconButton(
                        tooltip: 'Clear search'.tr,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: controller.clearSearch,
                      ),
            ),
          ),
        ),
        Obx(
          () => CategoryFilterWidget(
            categories: controller.filters,
            selectedId: controller.categoryId.value,
            onSelected: (id) => controller.categoryId.value = id,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => Obx(() => _productList(box.maxWidth)),
          ),
        ),
      ],
    );
  }

  Widget _productList(double width) {
    final reference = controller.catalog.reference.value;
    if (!controller.catalog.hasData) {
      if (reference.isLoading) return CustomWidget.listShimmer();
      return CustomWidget.messageWidget(
        icon: Icons.cloud_off_rounded,
        title: 'Products are not loaded',
        message: reference.errorMsg,
        btnText: 'Load products',
        callBack: controller.catalog.refreshReference,
      );
    }
    final List<ProductData> products = controller.shownProducts;
    if (products.isEmpty) {
      return CustomWidget.messageWidget(
        icon: Icons.search_off_rounded,
        title: 'No products found',
        message: 'Try another name, or choose a different category.',
      );
    }
    final int columns = gridColumns(width);
    return ListView.separated(
      padding: EdgeInsets.all(16.r),
      itemCount: GridRowWidget.rowCount(products.length, columns),
      separatorBuilder: (_, __) => 10.0.h.sizeBoxFromHeight(),
      itemBuilder:
          (_, row) => GridRowWidget<ProductData>(
            items: products,
            columns: columns,
            row: row,
            itemBuilder: (p) => ProductTileWidget(product: p),
          ),
    );
  }
}
