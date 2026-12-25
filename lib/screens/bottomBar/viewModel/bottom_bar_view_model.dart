import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class BottomBarViewModel extends BaseController {
  static const int home = 0, products = 1, billing = 2, sales = 3, more = 4;

  final AuthenticationViewModel authViewModel = Get.find();
  final CatalogController catalog = Get.find();
  final SyncController sync = Get.find();
  final RxInt selectedIndex = home.obs;

  Timer? _retryTimer;
  AppLifecycleListener? _lifecycle;

  @override
  void onReady() {
    super.onReady();
    _start();
    // The network can be up while the server is not, and then no connection
    // change ever comes to send the waiting bills.
    _retryTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _sendWaiting(),
    );
    _lifecycle = AppLifecycleListener(onResume: _sendWaiting);
  }

  @override
  void onClose() {
    _retryTimer?.cancel();
    _lifecycle?.dispose();
    super.onClose();
  }

  void _sendWaiting() {
    if (sync.waitingCount > 0) sync.flush();
  }

  Future<void> _start() async {
    // Waiting bills go first so the refreshed stock already includes them.
    await sync.flush();
    if (!authViewModel.isLoggedIn) return;
    await Future.wait([authViewModel.getMe(), catalog.load()]);
  }

  void changeTab(int index) {
    removeUnFocusManager();
    selectedIndex.value = index;
  }
}
