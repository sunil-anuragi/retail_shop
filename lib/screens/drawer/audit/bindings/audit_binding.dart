import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/audit/viewModel/audit_view_model.dart';

class AuditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuditViewModel());
  }
}
