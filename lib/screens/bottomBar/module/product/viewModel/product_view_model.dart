import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class ProductViewModel extends BaseController {
  final CatalogController catalog = Get.find();
  final TextEditingController searchController = TextEditingController();
  final RxString search = ''.obs;
  final RxnInt categoryId = RxnInt();

  late final PagedLoader<ProductData> products = PagedLoader(
    url: ApiUrl.products,
    query:
        () => {
          if (search.value.trim().isNotEmpty) 'search': search.value.trim(),
          if (categoryId.value != null) 'category_id': categoryId.value,
        },
    parse: (json) {
      final ProductModel model = ProductModel.fromJson(json);
      return (data: model.data, lastPage: model.lastPage, total: model.total);
    },
    offlineData:
        () => catalog.search(search.value, categoryId: categoryId.value),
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
    ever(Get.find<SyncController>().salesChanged, (_) => products.reload());
  }

  @override
  void onClose() {
    products.dispose();
    super.onClose();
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
