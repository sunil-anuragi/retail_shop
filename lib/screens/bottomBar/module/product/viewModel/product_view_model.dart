import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/tab_reload.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/save_controller.dart';

class ProductViewModel extends SaveController with TabReload {
  final CatalogController catalog = Get.find();
  final TextEditingController searchController = TextEditingController();
  final RxString search = ''.obs;
  final RxnInt categoryId = RxnInt();

  /// Shows switched-off products instead. For managers.
  final RxBool isInactive = false.obs;

  late final PagedLoader<ProductData> products = PagedLoader(
    url: ApiUrl.products,
    query:
        () => {
          if (search.value.trim().isNotEmpty) 'search': search.value.trim(),
          if (categoryId.value != null) 'category_id': categoryId.value,
          if (isInactive.value) 'inactive': 1,
        },
    parse: (json) {
      final ProductModel model = ProductModel.fromJson(json);
      return (data: model.data, lastPage: model.lastPage, total: model.total);
    },
    offlineData:
        () =>
            isInactive.value
                ? null
                : catalog.search(search.value, categoryId: categoryId.value),
  );

  @override
  void onInit() {
    super.onInit();
    products.reload();
    debounce(
      search,
      (_) => products.reload(),
      time: const Duration(milliseconds: 350),
    );
    reloadAfterSales(BottomBarViewModel.products, products.reload);
  }

  @override
  void onClose() {
    products.dispose();
    super.onClose();
  }

  void showInactive(bool value) {
    isInactive.value = value;
    products.reload();
  }

  /// API calling for add a product, or change [id]; closes the form
  Future<void> saveProduct(int? id, Map<String, dynamic> params) async {
    final reply = await save(
      id == null ? ApiUrl.products : ApiUrl.product(id),
      params,
      isUpdate: id != null,
    );
    if (reply == null) return;
    closeScreen();
    showSnack(msg: id == null ? 'Product added' : 'Product saved');
    _changed();
  }

  /// API calling for correct the stock; [changeMilli] can be below zero
  Future<bool> adjustStock(
    ProductData product,
    int changeMilli,
    String reason,
  ) async {
    final reply = await save(ApiUrl.stockAdjustments, {
      'product_id': product.id,
      'quantity': changeMilli / 1000,
      'reason': reason,
    });
    if (reply == null) return false;
    showSnack(
      msg: 'Stock is now @quantity'.trParams({
        'quantity':
            '${Quantity.format(parseMilli(reply['quantity']))} ${product.unitCode}',
      }),
    );
    _changed();
    return true;
  }

  /// Billing sells from the saved catalogue, so that is refreshed too.
  void _changed() {
    products.reload();
    catalog.refreshReference();
  }

  void selectCategory(int? id) {
    categoryId.value = id;
    products.reload();
  }

  void clearSearch() {
    searchController.clear();
    search.value = '';
  }
}
