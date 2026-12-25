import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';

class SupplierBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SupplierViewModel());
  }
}
