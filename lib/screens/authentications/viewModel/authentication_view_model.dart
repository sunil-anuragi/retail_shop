import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/bottomBar/view/bottom_bar_view.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/user_details.dart';

class AuthenticationViewModel extends BaseController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isPasswordHidden = true.obs;

  final Rx<AuthenticationModel> authModel = AuthenticationModel().obs;
  final Rx<ApiStatus<void>> loginStatus = ApiStatus<void>(data: null).obs;
  final UserDetails userDetails = UserDetails();

  bool get isLoggedIn => authModel.value.accessToken != null;

  Future<void> loadSavedUser() async {
    authModel.value = await userDetails.getSaveUserDetails;
  }

  /// API calling for login
  Future<void> login() async {
    if (loginStatus.value.isLoading) return;
    removeUnFocusManager();
    loginStatus.value = ApiStatus(
      data: null,
      apiStatusType: ApiStatusType.loading,
    );
    await apiService.postRequest(
      url: ApiUrl.login,
      params: {
        'email': emailController.text.trim(),
        'password': passwordController.text,
        'device_name': 'POS-COUNTER-${await userDetails.getCounterCode}',
      },
      onSuccess: (data) async {
        final AuthenticationModel login = AuthenticationModel.fromJson(
          data['response'],
        );
        await _forgetOtherShop(login.shop?.id);
        authModel.value = login;
        await userDetails.saveUserDetails(authModel.value);
        passwordController.clear();
        loginStatus.value = ApiStatus(data: null);
        Get.offAllNamed(BottomBarView.bottomBarView);
      },
      onError: (msg) {
        loginStatus.value = ApiStatus(
          data: null,
          apiStatusType: ApiStatusType.error,
          errorMsg: msg,
        );
      },
    );
  }

  /// After an expired session the next login can be for another shop, which
  /// must not see the saved products and held bills of the last one.
  Future<void> _forgetOtherShop(int? shopId) async {
    int? savedShopId;
    try {
      savedShopId = (await userDetails.getSaveUserDetails).shop?.id;
    } catch (_) {
      // An unreadable session is replaced by this login.
    }
    if (savedShopId == null || savedShopId == shopId) return;
    await userDetails.logoutUser();
    Get.find<CatalogController>().clear();
  }

  /// API calling for the current user, in case the role or shop changed
  Future<void> getMe() async {
    await apiService.getRequest(
      url: ApiUrl.me,
      onSuccess: (data) async {
        final AuthenticationModel me = AuthenticationModel.fromJson(
          data['response'],
        );
        authModel.update((auth) {
          auth?.user = me.user;
          auth?.shop = me.shop ?? auth.shop;
        });
        await userDetails.saveUserDetails(authModel.value);
      },
      onError: (_) {},
    );
  }

  /// API calling for logout. The device is signed out even when the server
  /// cannot be reached.
  Future<void> logout() async {
    await apiService.postRequest(
      url: ApiUrl.logout,
      onSuccess: (_) {},
      onError: (_) {},
    );
    await userDetails.logoutUser();
    Get.find<CatalogController>().clear();
    Get.offAllNamed(LoginView.loginView);
    authModel.value = AuthenticationModel();
  }
}
