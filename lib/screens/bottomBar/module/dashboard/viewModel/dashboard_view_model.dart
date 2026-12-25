import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/day_sales_loader.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class DashboardViewModel extends BaseController with DaySalesLoader {
  final AuthenticationViewModel auth = Get.find();
  final CatalogController catalog = Get.find();
  final SyncController sync = Get.find();

  final Rx<ApiStatus<List<SaleData>>> todaySales =
      ApiStatus(data: <SaleData>[]).obs;

  DaySummary get summary => DaySummary.fromSales(todaySales.value.data);

  @override
  void onInit() {
    super.onInit();
    getTodaySales();
    ever(sync.salesChanged, (_) => getTodaySales());
  }

  Future<void> getTodaySales() async {
    todaySales.value.apiStatusType = ApiStatusType.loading;
    todaySales.refresh();
    todaySales.value = await fetchDaySales(DateTime.now());
  }

  Future<void> refreshAll() =>
      Future.wait([getTodaySales(), catalog.refreshReference()]);
}
