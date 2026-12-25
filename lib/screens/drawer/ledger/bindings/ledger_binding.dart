import 'package:get/get.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/viewModel/ledger_view_model.dart';

class LedgerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LedgerViewModel(Get.arguments as LedgerParty));
  }
}
