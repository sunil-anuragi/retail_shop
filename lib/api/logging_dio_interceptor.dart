import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' as getx;
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/logger.dart';

/// Logs method, path and status only: headers carry the login token and bodies
/// carry customer details. Also returns to login when the token is refused.
class LoggingDioInterceptor extends Interceptor {
  static bool _isNavigatingToLogin = false;

  /// Several requests can fail with 401 together; only the first navigates.
  void _forceLogin() {
    if (_isNavigatingToLogin) return;
    if (getx.Get.currentRoute == LoginView.loginView) return;
    _isNavigatingToLogin = true;
    getx.Get.offAllNamed(LoginView.loginView);
    // Cleared a frame later so the closing screens do not rebuild without a user.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getx.Get.find<AuthenticationViewModel>().authModel.value =
          AuthenticationModel();
      _isNavigatingToLogin = false;
    });
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger(
      '${err.requestOptions.method} ${err.requestOptions.path} '
      '=> ${err.response?.statusCode ?? err.type.name}',
    );
    if (err.response?.statusCode == 401 &&
        err.requestOptions.path != ApiUrl.login) {
      _forceLogin();
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger(
      '${response.requestOptions.method} ${response.requestOptions.path} '
      '=> ${response.statusCode}',
    );
    handler.next(response);
  }
}
