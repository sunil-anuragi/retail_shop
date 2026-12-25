import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' as getx;
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/logging_dio_interceptor.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

typedef ApiSuccess = FutureOr<void> Function(Map<String, dynamic> data);
typedef ApiError = FutureOr<void> Function(String msg);
typedef ApiNetworkError = FutureOr<void> Function();

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: kIsWeb ? null : const Duration(seconds: 30),
    ),
  )..interceptors.add(LoggingDioInterceptor());

  @visibleForTesting
  static Dio get client => _dio;

  /// `data["response"]` in [onSuccess] is the decoded body.
  ///
  /// [onNetworkError] is called when no answer came back, so the request may or
  /// may not have reached the server. Without it, [onError] gets the message.
  /// A 401 calls neither: the interceptor has already opened the login screen.
  Future<void> getRequest({
    required String url,
    Map<String, dynamic>? query,
    required ApiSuccess onSuccess,
    required ApiError onError,
    ApiNetworkError? onNetworkError,
  }) => _send(
    () => _dio.get(url, queryParameters: query, options: _options(null)),
    onSuccess,
    onError,
    onNetworkError,
  );

  Future<void> postRequest({
    required String url,
    Map<String, dynamic>? params,
    Map<String, dynamic>? header,
    required ApiSuccess onSuccess,
    required ApiError onError,
    ApiNetworkError? onNetworkError,
    ApiNetworkError? onUnavailable,
  }) => _send(
    () => _dio.post(url, data: params ?? {}, options: _options(header)),
    onSuccess,
    onError,
    onNetworkError,
    onUnavailable,
  );

  Future<void> putRequest({
    required String url,
    Map<String, dynamic>? params,
    Map<String, dynamic>? header,
    required ApiSuccess onSuccess,
    required ApiError onError,
    ApiNetworkError? onNetworkError,
  }) => _send(
    () => _dio.put(url, data: params ?? {}, options: _options(header)),
    onSuccess,
    onError,
    onNetworkError,
  );

  /// Timed out, too many requests, or down for a restart: the same request can
  /// work later. Goes to `onUnavailable` where one is given, else `onError`.
  static const Set<int> _temporaryStatus = {408, 429, 502, 503, 504};

  Options _options(Map<String, dynamic>? header) {
    _dio.options.baseUrl = ApiUrl.baseUrl;
    final auth = getx.Get.find<AuthenticationViewModel>().authModel.value;
    return Options(
      contentType: Headers.jsonContentType,
      headers: {
        // Without this Laravel answers errors with HTML redirects.
        'Accept': 'application/json',
        if (auth.accessToken != null)
          'Authorization': 'Bearer ${auth.accessToken}',
        if (auth.shop?.id != null) 'X-Shop-Id': '${auth.shop!.id}',
        ...?header,
      },
    );
  }

  Future<void> _send(
    Future<Response> Function() request,
    ApiSuccess onSuccess,
    ApiError onError,
    ApiNetworkError? onNetworkError, [
    ApiNetworkError? onUnavailable,
  ]) async {
    final Response response;
    try {
      response = await request();
    } on DioException catch (e) {
      final Response? failed = e.response;
      if (failed == null) {
        if (onNetworkError != null) {
          await onNetworkError();
        } else {
          await onError(AppString.noConnection);
        }
      } else if (onUnavailable != null &&
          _temporaryStatus.contains(failed.statusCode)) {
        await onUnavailable();
      } else if (failed.statusCode != 401 ||
          e.requestOptions.path == ApiUrl.login) {
        await onError(errorFrom(failed));
      }
      return;
    }
    try {
      await onSuccess({'response': response.data});
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack, label: '$e');
      await onError('The server sent a reply this app could not read.');
    }
  }

  /// Validation errors come as field -> [messages]; other errors as `message`.
  @visibleForTesting
  static String errorFrom(Response response) {
    // A 5xx message is a stack trace or SQL text, not something for a cashier.
    if ((response.statusCode ?? 0) >= 500) {
      return 'The server had a problem. Try again in a moment.';
    }
    final dynamic body = response.data;
    if (body is Map) {
      final dynamic errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        return errors.values
            .expand((e) => e is Iterable ? e : [e])
            .map((e) => '$e'.tr)
            .join('\n');
      }
      if (response.statusCode == 404 &&
          '${body['message']}'.startsWith('No query results')) {
        return 'This record was not found.';
      }
      final dynamic message = body['message'] ?? body['error'];
      if (message != null) return '$message'.tr;
    }
    return 'Something went wrong';
  }
}

final ApiService apiService = ApiService();
