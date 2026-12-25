import 'package:get/get.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/drawer/stock/viewModel/stock_movement_view_model.dart';

class StockMovementBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(StockMovementViewModel(Get.arguments as ProductData?));
  }
}
