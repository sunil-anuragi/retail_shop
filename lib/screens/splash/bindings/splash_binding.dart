import 'package:get/get.dart';
import 'package:retail_shop/screens/authentications/bindings/authentication_binding.dart';
import 'package:retail_shop/screens/splash/viewModel/splash_view_model.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    AuthenticationBinding().dependencies();
    Get.put(SplashViewModel());
  }
}
