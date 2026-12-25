import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/purchase/viewModel/purchase_view_model.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';

class PurchaseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PurchaseViewModel());
    // Found first by a sheet, which would take it away when it closes.
    Get.put(SupplierViewModel());
  }
}
