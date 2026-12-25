import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/api/logging_dio_interceptor.dart';

/// A response captured from the real backend.
Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync());

typedef FakeAnswer = (int, Object?);

/// Answers the app's Dio client. A path without an answer behaves like a
/// server that cannot be reached.
class FakeApi implements HttpClientAdapter {
  final Map<String, FakeAnswer Function(RequestOptions)> answers = {};
  final List<RequestOptions> requests = [];

  FakeApi() {
    ApiService.client.httpClientAdapter = this;
    LoggingDioInterceptor.isLogging = false;
  }

  void on(String method, String path, Object? body, {int status = 200}) =>
      answers['$method $path'] = (_) => (status, body);

  void offline(String method, String path) => answers.remove('$method $path');

  List<RequestOptions> sent(String method, String path) =>
      requests.where((e) => e.method == method && e.path == path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final answer = answers['${options.method} ${options.path}'];
    if (answer == null) throw const SocketException('offline');
    final (int status, Object? body) = answer(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
