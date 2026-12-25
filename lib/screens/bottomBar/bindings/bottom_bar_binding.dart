import 'package:get/get.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/viewModel/customer_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/dashboard/viewModel/dashboard_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';

class BottomBarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomBarViewModel(), fenix: true);
    Get.lazyPut(() => DashboardViewModel(), fenix: true);
    Get.lazyPut(() => ProductViewModel(), fenix: true);
    Get.lazyPut(() => BillingViewModel(), fenix: true);
    Get.lazyPut(() => SalesViewModel(), fenix: true);
    Get.lazyPut(() => CustomerViewModel(), fenix: true);
  }
}
