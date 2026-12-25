import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/drawer/summary/model/shop_summary_model.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Runs [load] for every item, a few at a time, and keeps the order.
Future<List<R>> loadFew<T, R>(
  List<T> items,
  Future<R> Function(T item) load, {
  int parallel = 4,
}) async => [
  for (int i = 0; i < items.length; i += parallel)
    ...await Future.wait(
      items.sublist(i, math.min(i + parallel, items.length)).map(load),
    ),
];

/// Totals the server adds up from one date to another. Managers only.
mixin ShopSummaryLoader on BaseController {
  Future<ApiStatus<ShopSummary>> fetchSummary(DateTimeRange range) async {
    ApiStatus<ShopSummary> result = ApiStatus(
      data: ShopSummary(),
      apiStatusType: ApiStatusType.error,
    );
    await apiService.getRequest(
      url: ApiUrl.reportSummary,
      query: {
        'from': dateFormat.format(range.start),
        'to': dateFormat.format(range.end),
      },
      onSuccess:
          (data) =>
              result = ApiStatus(data: ShopSummary.fromJson(data['response'])),
      onError: (msg) => result.errorMsg = msg,
    );
    return result;
  }
}
