import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/category_filter_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class ProductView extends GetView<ProductViewModel> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Products', isShowDrawer: true),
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
              onSelected: controller.selectCategory,
            ),
          ),
          Expanded(
            child: PagedListWidget<ProductData>(
              loader: controller.products,
              itemBuilder:
                  (p) => ProductWidget(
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
        ],
      ),
    );
  }
}

class _ProductDetail extends StatelessWidget {
  final ProductData product;

  const _ProductDetail({required this.product});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            product.name,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          6.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            '${Money.format(product.sellingPrice)} per ${product.unitCode}',
            fontSize: 22,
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
          18.0.h.sizeBoxFromHeight(),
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
