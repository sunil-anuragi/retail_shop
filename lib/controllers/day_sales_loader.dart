import 'dart:math' as math;

import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Reads every page of one business date, for screens that show day totals.
mixin DaySalesLoader on BaseController {
  static const int _parallelPages = 4;

  Future<ApiStatus<List<SaleData>>> fetchDaySales(DateTime day) async {
    // By id, newest first: a bill posted meanwhile moves others to the next
    // page, where they would be counted twice.
    final Map<int?, SaleData> sales = {};
    int lastPage = 1;
    bool isComplete = true;
    String? error;

    Future<SaleModel?> load(int page) async {
      SaleModel? model;
      await apiService.getRequest(
        url: ApiUrl.sales,
        query: {
          'business_date': dateFormat.format(day),
          'per_page': 100,
          'page': page,
        },
        onSuccess: (data) => model = SaleModel.fromJson(data['response']),
        onError: (msg) => error = msg,
      );
      return model;
    }

    // The first page says how many there are; the rest load a few at a time.
    for (int page = 1; page <= lastPage && isComplete;) {
      final int count =
          page == 1 ? 1 : math.min(_parallelPages, lastPage - page + 1);
      final List<SaleModel?> models = await Future.wait([
        for (int i = 0; i < count; i++) load(page + i),
      ]);
      for (final SaleModel? model in models) {
        if (model == null) {
          isComplete = false;
          continue;
        }
        lastPage = math.max(lastPage, model.lastPage);
        for (final SaleData sale in model.data) {
          sales.putIfAbsent(sale.id, () => sale);
        }
      }
      page += count;
    }
    // Part of a day would look like a real total, so an error discards it.
    return error == null
        ? ApiStatus(data: isComplete ? sales.values.toList() : [])
        : ApiStatus(
          data: [],
          apiStatusType: ApiStatusType.error,
          errorMsg: error,
        );
  }
}
