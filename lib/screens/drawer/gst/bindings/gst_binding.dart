import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/gst/viewModel/gst_view_model.dart';

class GstBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GstViewModel());
  }
}
