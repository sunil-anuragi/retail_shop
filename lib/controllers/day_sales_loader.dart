import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Reads every page of one business date, for screens that show day totals.
mixin DaySalesLoader on BaseController {
  Future<ApiStatus<List<SaleData>>> fetchDaySales(DateTime day) async {
    final List<SaleData> sales = [];
    int page = 1, lastPage = 1;
    String? error;
    do {
      bool loaded = false;
      await apiService.getRequest(
        url: ApiUrl.sales,
        query: {
          'business_date': dateFormat.format(day),
          'per_page': 100,
          'page': page,
        },
        onSuccess: (data) {
          final SaleModel model = SaleModel.fromJson(data['response']);
          sales.addAll(model.data);
          lastPage = model.lastPage;
          loaded = true;
        },
        onError: (msg) => error = msg,
      );
      if (!loaded) break;
      page++;
    } while (page <= lastPage);
    // Part of a day would look like a real total, so an error discards it.
    return error == null
        ? ApiStatus(data: sales)
        : ApiStatus(
          data: [],
          apiStatusType: ApiStatusType.error,
          errorMsg: error,
        );
  }
}
