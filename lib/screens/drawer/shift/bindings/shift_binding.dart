import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/shift/viewModel/shift_view_model.dart';

class ShiftBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ShiftViewModel());
  }
}
