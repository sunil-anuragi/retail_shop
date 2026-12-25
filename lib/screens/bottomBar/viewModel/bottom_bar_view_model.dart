import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class BottomBarViewModel extends BaseController {
  static const int home = 0,
      products = 1,
      billing = 2,
      sales = 3,
      customers = 4;

  final AuthenticationViewModel authViewModel = Get.find();
  final CatalogController catalog = Get.find();
  final SyncController sync = Get.find();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final RxInt selectedIndex = home.obs;

  @override
  void onReady() {
    super.onReady();
    _start();
  }

  Future<void> _start() async {
    // Waiting bills go first so the refreshed stock already includes them.
    await sync.flush();
    if (!authViewModel.isLoggedIn) return;
    await Future.wait([authViewModel.getMe(), catalog.load()]);
  }

  void openDrawer() => scaffoldKey.currentState?.openDrawer();

  void changeTab(int index) {
    removeUnFocusManager();
    selectedIndex.value = index;
  }
}
