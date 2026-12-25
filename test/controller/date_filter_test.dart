import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/gst/viewModel/gst_view_model.dart';
import 'package:retail_shop/screens/drawer/summary/viewModel/summary_view_model.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

void main() {
  late FakeApi api;

  setUp(() async {
    api = await setUpApp();
    await putControllers();
  });
  tearDown(Get.reset);

  Future<void> wait() => Future.delayed(const Duration(milliseconds: 80));

  final DateTimeRange november = DateTimeRange(
    start: DateTime(2026, 11),
    end: DateTime(2026, 11, 30),
  );

  /// Pages of three bills: two of December, two of November, then October.
  FakeAnswer page(RequestOptions r) {
    final int page = r.queryParameters['page'];
    final int month = [12, 12, 11, 11, 10, 10, 10, 10][page - 1];
    return (
      200,
      {
        'last_page': 8,
        'data': [
          for (int i = 0; i < 3; i++)
            {
              'id': 100 - page * 3 - i,
              'final_amount': 100,
              'business_date': '2026-$month-0${3 - i}T00:00:00.000000Z',
            },
        ],
      },
    );
  }

  test('sales of a range skip newer bills and stop at older ones', () async {
    Get.put(BottomBarViewModel());
    final SalesViewModel vm = Get.put(SalesViewModel());
    await wait();
    api.answers['GET sales'] = page;
    api.requests.clear();
    vm.selectRange(november);
    await wait();
    final status = vm.sales.status.value;
    expect(status.isLoading, isFalse);
    expect(status.data, hasLength(6));
    expect(status.data.every((s) => s.businessDate!.month == 11), isTrue);
    expect(vm.sales.hasMore, isFalse);
    expect(api.sent('GET', 'sales'), hasLength(5));
    expect(vm.totals.value!.netSales, 226300);
    expect(api.sent('GET', 'reports/summary').single.queryParameters, {
      'from': '2026-11-01',
      'to': '2026-11-30',
    });
  });

  test('a page that fails on the way is an error, not a short list', () async {
    Get.put(BottomBarViewModel());
    final SalesViewModel vm = Get.put(SalesViewModel());
    await wait();
    api.answers['GET sales'] =
        (r) =>
            r.queryParameters['page'] == 3
                ? (500, {'message': 'broken'})
                : page(r);
    vm.selectRange(november);
    await wait();
    expect(vm.sales.status.value.isError, isTrue);
  });

  test('the server is asked for one day directly', () async {
    Get.put(BottomBarViewModel());
    final SalesViewModel vm = Get.put(SalesViewModel());
    await wait();
    final DateTime day = DateTime(2026, 11, 5);
    vm.selectRange(DateTimeRange(start: day, end: day));
    await wait();
    expect(
      api.sent('GET', 'sales').last.queryParameters['business_date'],
      '2026-11-05',
    );
    // Taxable value less what the goods cost.
    expect(vm.sales.status.value.data.first.profit, 24554 - 24000);
  });

  test('GST of several months is added up', () async {
    final GstViewModel vm = Get.put(GstViewModel());
    await wait();
    int byRate() =>
        vm.summary.value.data.rates.fold(0, (sum, r) => sum + r.tax);
    final int one = vm.summary.value.data.totals.tax;
    final int oneByRate = byRate();
    api.requests.clear();
    vm.selectRange(
      DateTimeRange(start: DateTime(2026, 10, 9), end: DateTime(2026, 12, 2)),
    );
    await wait();
    final data = vm.summary.value.data;
    expect(data.totals.tax, one * 3);
    expect(data.rates, hasLength(3));
    expect(byRate(), oneByRate * 3);
    expect(vm.isOneMonth, isFalse);
    expect(
      api.sent('GET', 'gst/summary').map((r) => r.queryParameters['month']),
      ['2026-10', '2026-11', '2026-12'],
    );
  });

  test('the graph has a bar for each day, or none if one fails', () async {
    final SummaryViewModel vm = Get.put(SummaryViewModel());
    await wait();
    expect(vm.graph.value.data, hasLength(7));
    expect(vm.graph.value.data.last.profit, 8747 - 92050);
    final answer = api.answers['GET reports/summary']!;
    int calls = 0;
    api.answers['GET reports/summary'] =
        (r) => ++calls == 4 ? (500, {'message': 'broken'}) : answer(r);
    await vm.getSummary();
    expect(vm.summary.value.isError, isFalse);
    expect(vm.graph.value.isError, isTrue);
    await vm.getGraph();
    expect(vm.graph.value.data, hasLength(7));
  });
}
