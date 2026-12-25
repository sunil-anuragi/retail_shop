import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_panel_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/held_bills_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/total_bar_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/category_filter_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

class BillingView extends GetView<BillingViewModel> {
  const BillingView({super.key});

  Future<void> _scan() async {
    final dynamic code = await Get.toNamed(
      BarcodeScannerView.barcodeScannerView,
    );
    if (code is String) await controller.addByCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = context.isWideLayout;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'New bill',
        isShowDrawer: true,
        actions: [
          Obx(
            () =>
                controller.heldBills.isEmpty
                    ? const SizedBox.shrink()
                    : TextButton.icon(
                      onPressed:
                          () =>
                              CustomWidget.bottomSheet(const HeldBillsWidget()),
                      icon: const Icon(Icons.pause_circle_outline_rounded),
                      label: CustomWidget.text(
                        '${controller.heldBills.length} on hold',
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
                    ),
          ),
        ],
      ),
      body: isWide ? _wide() : _phone(),
    );
  }

  Widget _wide() {
    return Row(
      children: [
        Expanded(flex: 3, child: _products()),
        const VerticalDivider(width: 1),
        const Expanded(
          flex: 2,
          child: ColoredBox(
            color: AppColors.whiteColor,
            child: Column(
              children: [Expanded(child: CartPanelWidget()), TotalBarWidget()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _phone() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: Obx(
            () => SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  backgroundColor: AppColors.whiteColor,
                  selectedBackgroundColor: AppColors.primaryLightColor,
                  side: const BorderSide(color: AppColors.borderColor),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                segments: [
                  _segment(false, 'Products'),
                  _segment(
                    true,
                    controller.cart.isEmpty
                        ? 'Bill'
                        : 'Bill (${controller.cart.length})',
                  ),
                ],
                selected: {controller.isBillShown.value},
                onSelectionChanged: (v) {
                  controller.removeUnFocusManager();
                  controller.isBillShown.value = v.first;
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: Obx(
            () =>
                controller.isBillShown.value
                    ? const CartPanelWidget()
                    : _products(),
          ),
        ),
        const TotalBarWidget(),
      ],
    );
  }

  ButtonSegment<bool> _segment(bool value, String label) => ButtonSegment(
    value: value,
    label: CustomWidget.text(
      label,
      fontWeight: FontWeight.w600,
      color:
          controller.isBillShown.value == value
              ? AppColors.primaryColor
              : AppColors.textColor,
    ),
  );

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
                        tooltip: 'Scan barcode',
                        color: AppColors.primaryColor,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        onPressed: _scan,
                      )
                      : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: controller.clearSearch,
                      ),
            ),
          ),
        ),
        Obx(
          () => CategoryFilterWidget(
            categories: controller.catalog.categories,
            selectedId: controller.categoryId.value,
            onSelected: (id) => controller.categoryId.value = id,
          ),
        ),
        Expanded(child: Obx(_productList)),
      ],
    );
  }

  Widget _productList() {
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
    final List<ProductData> products = controller.catalog.search(
      controller.search.value,
      categoryId: controller.categoryId.value,
    );
    // Read here so the quantities below follow the cart.
    final Map<int, int> inCart = {
      for (final item in controller.cart) item.productId: item.quantityMilli,
    };
    if (products.isEmpty) {
      return CustomWidget.messageWidget(
        icon: Icons.search_off_rounded,
        title: 'No products found',
        message: 'Try another name, or choose a different category.',
      );
    }
    return ListView.separated(
      padding: EdgeInsets.all(16.r),
      itemCount: products.length,
      separatorBuilder: (_, __) => 8.0.h.sizeBoxFromHeight(),
      itemBuilder:
          (_, i) => ProductWidget(
            product: products[i],
            isShowAdd: true,
            inCartMilli: inCart[products[i].id] ?? 0,
            onTap: () => controller.addProduct(products[i]),
          ),
    );
  }
}
