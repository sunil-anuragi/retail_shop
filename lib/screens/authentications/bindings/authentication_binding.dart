import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/product_photos.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';

/// Controllers that live as long as the app does.
class AuthenticationBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<AuthenticationViewModel>()) return;
    Get.put(AuthenticationViewModel(), permanent: true);
    Get.put(CatalogController(), permanent: true);
    Get.put(SyncController(), permanent: true);
    Get.put(ProductPhotos(), permanent: true);
  }
}
