import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/expense/viewModel/expense_view_model.dart';

class ExpenseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ExpenseViewModel());
  }
}
