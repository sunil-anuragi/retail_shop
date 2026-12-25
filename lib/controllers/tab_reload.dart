import 'package:get/get.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Reloads a tab after new sales, but only once it is on screen. Billing makes
/// many sales in a row, and reloading hidden tabs for each would be wasted.
mixin TabReload on BaseController {
  void reloadAfterSales(int tab, void Function() reload) {
    final RxInt selected = Get.find<BottomBarViewModel>().selectedIndex;
    bool isStale = false;
    void check() {
      if (!isStale || selected.value != tab) return;
      isStale = false;
      reload();
    }

    ever(Get.find<SyncController>().salesChanged, (_) {
      isStale = true;
      check();
    });
    ever(selected, (_) => check());
  }
}
