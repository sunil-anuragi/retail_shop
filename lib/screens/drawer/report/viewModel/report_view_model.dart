import 'package:get/get.dart';
import 'package:retail_shop/controllers/day_sales_loader.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/util/base_controller.dart';

class ReportViewModel extends BaseController with DaySalesLoader {
  final Rx<DateTime> date = DateTime.now().obs;
  final Rx<ApiStatus<List<SaleData>>> sales =
      ApiStatus(data: <SaleData>[]).obs;

  DaySummary get summary => DaySummary.fromSales(sales.value.data);

  @override
  void onInit() {
    super.onInit();
    getReport();
  }

  Future<void> selectDate(DateTime day) async {
    date.value = day;
    await getReport();
  }

  Future<void> getReport() async {
    final DateTime day = date.value;
    sales.value = ApiStatus(data: [], apiStatusType: ApiStatusType.loading);
    final ApiStatus<List<SaleData>> result = await fetchDaySales(day);
    // Ignore a slow answer for a date no longer chosen.
    if (day == date.value) sales.value = result;
  }
}
