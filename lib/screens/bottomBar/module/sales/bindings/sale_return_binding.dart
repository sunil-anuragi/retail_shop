import 'package:get/get.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sale_return_view_model.dart';

class SaleReturnBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SaleReturnViewModel(Get.arguments as SaleData));
  }
}
