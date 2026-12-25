import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' as getx;
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/logger.dart';

/// Prints the url, payload and response of every call to the console, in debug
/// builds only because bodies carry customer details. Passwords, PINs and
/// tokens are hidden. Also returns to login when the token is refused.
class LoggingDioInterceptor extends Interceptor {
  static bool isLogging = kDebugMode;
  static bool _isNavigatingToLogin = false;

  static const String _startedAt = 'startedAt';
  static final RegExp _secret = RegExp(
    r'password|secret|^pin$|(^|_)token$',
    caseSensitive: false,
  );

  /// Android cuts off longer console lines.
  static const int _lineLength = 800;

  /// Above this a body is printed without line breaks: the console is slowed
  /// down on purpose by Flutter and would lag behind the app.
  static const int _prettyLimit = 10000;

  static Object? _hideSecrets(Object? body) => switch (body) {
    Map() => {
      for (final MapEntry(:key, :value) in body.entries)
        '$key':
            value != null && _secret.hasMatch('$key')
                ? '***'
                : _hideSecrets(value),
    },
    List() => [for (final e in body) _hideSecrets(e)],
    _ => body,
  };

  static String _format(Object? body) {
    if (body == null || body is Map && body.isEmpty) return '-';
    if (body is! Map && body is! List) return '$body';
    final Object? safe = _hideSecrets(body);
    final String text = jsonEncode(safe, toEncodable: (e) => '$e');
    if (text.length > _prettyLimit) return text;
    return JsonEncoder.withIndent('  ', (e) => '$e').convert(safe);
  }

  /// One block per call, so calls made together do not mix.
  static void _log(RequestOptions request, String result, Object? body) {
    if (!isLogging) return;
    final Object? start = request.extra[_startedAt];
    final String time =
        start is DateTime
            ? ' (${DateTime.now().difference(start).inMilliseconds} ms)'
            : '';
    final String block =
        '┌── API ${request.method} $result$time\n'
        'URL: ${request.uri}\n'
        'PAYLOAD: ${_format(request.data)}\n'
        'RESPONSE: ${_format(body)}\n'
        '└──';
    for (final String line in block.split('\n')) {
      for (int i = 0; i == 0 || i < line.length; i += _lineLength) {
        logger(
          line.substring(
            i,
            i + _lineLength < line.length ? i + _lineLength : line.length,
          ),
        );
      }
    }
  }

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
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAt] = DateTime.now();
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(
      err.requestOptions,
      '${err.response?.statusCode ?? err.type.name}',
      err.response?.data ?? err.error ?? err.message,
    );
    if (err.response?.statusCode == 401 &&
        err.requestOptions.path != ApiUrl.login) {
      _forceLogin();
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, '${response.statusCode}', response.data);
    handler.next(response);
  }
}
