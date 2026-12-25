import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/shop_summary_loader.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/drawer/summary/model/profit_period.dart';
import 'package:retail_shop/screens/drawer/summary/model/shop_summary_model.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/date_ranges.dart';

class SummaryViewModel extends BaseController with ShopSummaryLoader {
  final Rx<DateTimeRange> range = DateRanges.today.obs;
  final Rx<ApiStatus<ShopSummary>> summary = ApiStatus(data: ShopSummary()).obs;

  /// Bars of the graph, oldest first.
  final Rx<ApiStatus<List<ProfitPeriod>>> graph =
      ApiStatus(data: <ProfitPeriod>[]).obs;

  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    getSummary();
  }

  void selectRange(DateTimeRange value) {
    range.value = value;
    getSummary();
  }

  Future<void> getSummary() async {
    final int id = ++_requestId;
    summary.value = ApiStatus(
      data: ShopSummary(),
      apiStatusType: ApiStatusType.loading,
    );
    graph.value = ApiStatus(data: [], apiStatusType: ApiStatusType.loading);
    final ApiStatus<ShopSummary> result = await fetchSummary(range.value);
    // Ignore a slow answer for dates no longer chosen.
    if (id != _requestId) return;
    summary.value = result;
    if (!result.isError) await getGraph();
  }

  Future<void> getGraph() async {
    final int id = _requestId;
    graph.value = ApiStatus(data: [], apiStatusType: ApiStatusType.loading);
    String? error;
    final List<ProfitPeriod> periods = await loadFew(
      ProfitPeriod.split(range.value),
      (part) async {
        final ApiStatus<ShopSummary> s = await fetchSummary(part.$1);
        if (s.isError) error = s.errorMsg ?? '';
        return ProfitPeriod(part.$1, s.data, part.$2);
      },
    );
    if (id != _requestId) return;
    // A missing bar would look like a day without profit.
    graph.value =
        error == null
            ? ApiStatus(data: periods)
            : ApiStatus(
              data: [],
              apiStatusType: ApiStatusType.error,
              errorMsg: error,
            );
  }
}
