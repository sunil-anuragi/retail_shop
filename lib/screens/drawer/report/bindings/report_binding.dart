import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/report/viewModel/report_view_model.dart';

class ReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportViewModel>(() => ReportViewModel());
  }
}
