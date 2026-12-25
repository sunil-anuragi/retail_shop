import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/total_bar_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/view/product_form_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/adjust_stock_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/category_filter_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_card_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_photo_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/stock/view/stock_movement_view.dart';
import 'package:retail_shop/screens/bottomBar/widget/bottom_nav_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class ProductView extends GetView<ProductViewModel> {
  const ProductView({super.key});

  void _openBill() {
    Get.find<BillingViewModel>().isBillShown.value = true;
    Get.find<BottomBarViewModel>().changeTab(BottomBarViewModel.billing);
  }

  Widget _menu() => PopupMenuButton<VoidCallback>(
    tooltip: 'More'.tr,
    onSelected: (action) => action(),
    itemBuilder:
        (_) => [
          PopupMenuItem(
            value: () => controller.showInactive(!controller.isInactive.value),
            child: CustomWidget.text(
              controller.isInactive.value
                  ? 'Show products on sale'
                  : 'Show switched-off products',
            ),
          ),
          PopupMenuItem(
            value: () => Get.toNamed(StockMovementView.stockMovementView),
            child: CustomWidget.text('Stock history'),
          ),
        ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Products',
        actions: [
          Obx(
            () =>
                controller.catalog.isManager
                    ? Row(
                      children: [
                        IconButton(
                          tooltip: 'Add product'.tr,
                          icon: const Icon(Icons.add_rounded),
                          onPressed:
                              () =>
                                  Get.toNamed(ProductFormView.productFormView),
                        ),
                        _menu(),
                      ],
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
            child: Obx(
              () => CustomWidget.customTextFormField(
                controller: controller.searchController,
                hintText: 'Search by name or SKU',
                textInputAction: TextInputAction.search,
                onChange: (v) => controller.search.value = v,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon:
                    controller.search.value.isEmpty
                        ? null
                        : IconButton(
                          tooltip: 'Clear search'.tr,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: controller.clearSearch,
                        ),
              ),
            ),
          ),
          Obx(
            () =>
                controller.isInactive.value
                    ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomWidget.text(
                              'Switched-off products. They cannot be sold.',
                              color: AppColors.pendingColor,
                            ),
                          ),
                          TextButton(
                            onPressed: () => controller.showInactive(false),
                            child: CustomWidget.text(
                              'Back',
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          Obx(
            () => CategoryFilterWidget(
              categories: controller.catalog.categories,
              selectedId: controller.categoryId.value,
              onSelected: controller.selectCategory,
            ),
          ),
          Expanded(
            child: PagedListWidget<ProductData>(
              isGrid: true,
              loader: controller.products,
              itemBuilder:
                  (p) => ProductCardWidget(
                    product: p,
                    onTap:
                        () => CustomWidget.bottomSheet(
                          _ProductDetail(product: p),
                        ),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.search_off_rounded,
                title: 'No products found',
                message: 'Try another name, or choose a different category.',
              ),
            ),
          ),
          TotalBarWidget(
            onNext: _openBill,
            bottomSpace: context.isWideLayout ? 0 : NewBillButton.raise,
          ),
        ],
      ),
    );
  }
}

class _ProductDetail extends StatelessWidget {
  final ProductData product;

  const _ProductDetail({required this.product});

  void _open(String route) {
    Get.back();
    Get.toNamed(route, arguments: product);
  }

  void _adjust() {
    Get.back();
    CustomWidget.bottomSheet(AdjustStockWidget(product: product));
  }

  Widget _managerActions() => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: CustomWidget.customOutlineButton(
              btnText: 'Edit',
              icon: Icons.edit_outlined,
              callBack: () => _open(ProductFormView.productFormView),
            ),
          ),
          12.0.w.sizeBoxFromWidth(),
          Expanded(
            child: CustomWidget.customOutlineButton(
              btnText: 'Fix stock',
              icon: Icons.tune_rounded,
              callBack: _adjust,
            ),
          ),
        ],
      ),
      12.0.h.sizeBoxFromHeight(),
      CustomWidget.customOutlineButton(
        btnText: 'Stock history',
        icon: Icons.history_rounded,
        callBack: () => _open(StockMovementView.stockMovementView),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.0.h.sizeBoxFromHeight(),
          ProductPhotoWidget(product: product),
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            product.name,
            fontSize: AppFontSize.title,
            fontWeight: FontWeight.w700,
          ),
          6.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            '@amount per @unit'.trParams({
              'amount': Money.format(product.sellingPrice),
              'unit': product.unitCode,
            }),
            fontSize: AppFontSize.heading,
            fontWeight: FontWeight.w800,
            tabular: true,
          ),
          10.0.h.sizeBoxFromHeight(),
          StockLabel(product: product),
          const Divider(height: 28),
          CustomWidget.amountRow('SKU', product.sku),
          CustomWidget.amountRow(
            'Barcode',
            product.barcodes.isEmpty ? 'None' : product.barcodes.join(', '),
          ),
          CustomWidget.amountRow('HSN / SAC', product.hsnSac ?? 'None'),
          CustomWidget.amountRow('GST', product.taxName ?? 'None'),
          CustomWidget.amountRow(
            'Reorder at',
            '${Quantity.format(product.reorderLevelMilli)} ${product.unitCode}',
          ),
          if (product.purchaseCost != null)
            CustomWidget.amountRow('Cost', Money.format(product.purchaseCost!)),
          18.0.h.sizeBoxFromHeight(),
          if (Get.find<ProductViewModel>().catalog.isManager) ...[
            _managerActions(),
            12.0.h.sizeBoxFromHeight(),
          ],
          if (product.isActive)
            CustomWidget.customButton(
              btnText: 'Add to bill',
              icon: Icons.add_shopping_cart_rounded,
              callBack: () {
                final BillingViewModel billing = Get.find();
                Get.back();
                if (billing.addProduct(product)) {
                  billing.showSnack(msg: 'Added to bill');
                }
              },
            ),
        ],
      ),
    );
  }
}
