import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/day_sales_loader.dart';
import 'package:retail_shop/controllers/tab_reload.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class DashboardViewModel extends BaseController with DaySalesLoader, TabReload {
  final AuthenticationViewModel auth = Get.find();
  final CatalogController catalog = Get.find();

  final Rx<ApiStatus<List<SaleData>>> todaySales =
      ApiStatus(data: <SaleData>[]).obs;

  /// Totals of [todaySales], worked out once per load.
  DaySummary summary = DaySummary();

  @override
  void onInit() {
    super.onInit();
    getTodaySales();
    reloadAfterSales(BottomBarViewModel.home, getTodaySales);
  }

  Future<void> getTodaySales() async {
    todaySales.value.apiStatusType = ApiStatusType.loading;
    todaySales.refresh();
    final ApiStatus<List<SaleData>> result = await fetchDaySales(
      DateTime.now(),
    );
    summary = DaySummary.fromSales(result.data);
    todaySales.value = result;
  }

  Future<void> refreshAll() =>
      Future.wait([getTodaySales(), catalog.refreshReference()]);
}
