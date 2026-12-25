import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/api/logging_dio_interceptor.dart';

import '../helper/fake_api.dart';

void main() {
  late FakeApi api;
  final List<String> lines = [];
  final DebugPrintCallback original = debugPrint;

  setUp(() {
    api = FakeApi();
    LoggingDioInterceptor.isLogging = true;
    lines.clear();
    debugPrint = (msg, {wrapWidth}) => lines.add(msg ?? '');
    ApiService.client.options.baseUrl = 'http://shop.test/api/v1/';
  });
  tearDown(() {
    debugPrint = original;
    LoggingDioInterceptor.isLogging = false;
  });

  test('prints url, payload and response without secrets', () async {
    api.on('POST', 'auth/login', {
      'access_token': 'tok-1',
      'user': {'name': 'Asha', 'pincode': '395001'},
    });
    await ApiService.client.post(
      'auth/login',
      data: {'email': 'a@b.c', 'password': 'uat', 'pin': '1234'},
      queryParameters: {'page': 2},
    );
    final String log = lines.join('\n');
    expect(log, contains('POST 200'));
    expect(log, contains('URL: http://shop.test/api/v1/auth/login?page=2'));
    expect(log, contains('"email": "a@b.c"'));
    expect(log, contains('"name": "Asha"'));
    expect(log, contains('"pincode": "395001"'));
    for (final secret in ['tok-1', 'uat', '1234']) {
      expect(log, isNot(contains(secret)));
    }
  });

  test('prints errors, and long bodies in full', () async {
    final String long = 'x' * 25000;
    api.on('GET', 'sales', {'message': long}, status: 422);
    await expectLater(ApiService.client.get('sales'), throwsException);
    expect(lines.first, contains('GET 422'));
    expect(lines.every((e) => e.length <= 800), isTrue);
    expect(lines.join(), contains(long));

    lines.clear();
    await expectLater(ApiService.client.get('nowhere'), throwsException);
    expect(lines.first, contains('GET '));
    expect(lines.join(), contains('offline'));
  });
}
