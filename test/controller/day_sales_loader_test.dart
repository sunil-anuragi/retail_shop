import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/day_sales_loader.dart';
import 'package:retail_shop/util/base_controller.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

class _Loader extends BaseController with DaySalesLoader {}

void main() {
  late FakeApi api;

  setUp(() async {
    api = await setUpApp();
    await putControllers();
  });
  tearDown(Get.reset);

  /// Six pages of two; each page starts with the last sale of the one before.
  FakeAnswer page(int page) => (
    200,
    {
      'current_page': page,
      'last_page': 6,
      'data': [
        {'id': 100 - page, 'final_amount': 100},
        {'id': 99 - page, 'final_amount': 100},
      ],
    },
  );

  test('reads every page in order and counts a moved sale once', () async {
    api.answers['GET sales'] = (r) => page(r.queryParameters['page']);
    final result = await _Loader().fetchDaySales(DateTime(2026, 12, 25));
    expect(api.sent('GET', 'sales'), hasLength(6));
    expect(result.data.map((e) => e.id), [99, 98, 97, 96, 95, 94, 93]);
  });

  test('a missing page is an error, not a smaller total', () async {
    api.answers['GET sales'] =
        (r) =>
            r.queryParameters['page'] == 4
                ? (500, {'message': 'x'})
                : page(r.queryParameters['page']);
    final result = await _Loader().fetchDaySales(DateTime(2026, 12, 25));
    expect(result.isError, isTrue);
    expect(result.data, isEmpty);
  });
}
