import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/drawer/stock/model/stock_movement_model.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Stock history of [product], or of the whole shop.
class StockMovementViewModel extends BaseController {
  StockMovementViewModel(this.product);

  final ProductData? product;

  late final PagedLoader<StockMovementData> movements = PagedLoader(
    url: ApiUrl.stockMovements,
    query: () => {if (product != null) 'product_id': product!.id},
    parse: (json) => parsePage(json, StockMovementData.fromJson),
  );

  @override
  void onInit() {
    super.onInit();
    movements.reload();
  }

  @override
  void onClose() {
    movements.dispose();
    super.onClose();
  }
}
