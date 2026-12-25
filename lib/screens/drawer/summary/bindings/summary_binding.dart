import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/summary/viewModel/summary_view_model.dart';

class SummaryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SummaryViewModel());
  }
}
