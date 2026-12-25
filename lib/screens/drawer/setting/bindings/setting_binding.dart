import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/setting/viewModel/setting_view_model.dart';

class SettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SettingViewModel());
  }
}
