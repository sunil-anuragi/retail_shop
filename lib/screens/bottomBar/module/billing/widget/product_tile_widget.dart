import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_card_widget.dart';

/// Product on the billing screen. A tap anywhere on it adds one.
class ProductTileWidget extends GetView<BillingViewModel> {
  final ProductData product;

  const ProductTileWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ProductCardWidget(
      product: product,
      isStockShown: false,
      onTap: () => controller.addProduct(product),
    );
  }
}
