import 'package:get/get.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/view/bottom_bar_view.dart';
import 'package:retail_shop/util/base_controller.dart';

class SplashViewModel extends BaseController {
  final AuthenticationViewModel authViewModel = Get.find();

  /// Goes straight to the counter when signed in, even without a connection.
  @override
  Future<void> onReady() async {
    super.onReady();
    try {
      await authViewModel.loadSavedUser();
    } catch (_) {
      // An unreadable session only means logging in again.
    }
    Get.offAllNamed(
      authViewModel.isLoggedIn
          ? BottomBarView.bottomBarView
          : LoginView.loginView,
    );
  }
}
