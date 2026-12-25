import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/shop_summary_loader.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/controllers/tab_reload.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/summary/model/shop_summary_model.dart';
import 'package:retail_shop/services/receipt_service.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/save_controller.dart';

class SalesViewModel extends SaveController with TabReload, ShopSummaryLoader {
  final CatalogController catalog = Get.find();
  final Rx<DateTimeRange> range = DateRanges.today.obs;

  /// Totals of [range] for a manager. Null while loading, for a cashier, and
  /// without a connection.
  final Rxn<ShopSummary> totals = Rxn<ShopSummary>();
  final Rxn<SaleData> sale = Rxn<SaleData>();
  final RxBool isPrinting = false.obs;

  late final PagedLoader<SaleData> sales = PagedLoader(
    url: ApiUrl.sales,
    query:
        () => {
          if (range.value.isOneDay)
            'business_date': dateFormat.format(range.value.start)
          else
            'per_page': 100,
        },
    // The server filters by one day only. It sends the newest bills first, so
    // reading stops at a page that is all older than the first day.
    keep: (s) => range.value.isOneDay || range.value.holds(s.businessDate),
    isPast:
        (page) =>
            !range.value.isOneDay &&
            page.every(
              (s) => s.businessDate?.isBefore(range.value.start) ?? false,
            ),
    parse: (json) {
      final SaleModel model = SaleModel.fromJson(json);
      return (data: model.data, lastPage: model.lastPage, total: model.total);
    },
  );

  @override
  void onInit() {
    super.onInit();
    reload();
    reloadAfterSales(BottomBarViewModel.sales, reload);
  }

  @override
  void onClose() {
    sales.dispose();
    super.onClose();
  }

  void selectRange(DateTimeRange value) {
    range.value = value;
    totals.value = null;
    sales.restart();
    _getTotals();
  }

  Future<void> reload() => Future.wait([sales.reload(), _getTotals()]);

  Future<void> _getTotals() async {
    if (!catalog.isManager) return;
    final DateTimeRange asked = range.value;
    final result = await fetchSummary(asked);
    if (asked != range.value) return;
    totals.value = result.isError ? null : result.data;
  }

  bool canReverse(SaleData data) =>
      catalog.isManager && data.id != null && !data.isVoided;

  /// API calling for cancel a whole bill; the server allows it only the same day
  Future<bool> voidSale(SaleData data, String reason) async {
    final Map<String, dynamic>? reply = await save(ApiUrl.voidSale(data.id!), {
      'reason': reason,
    });
    if (reply == null) return false;
    sale.value = SaleData.fromJson(reply);
    showSnack(
      msg: 'Bill @number is void'.trParams({'number': '${data.invoiceNumber}'}),
    );
    catalog.refreshReference();
    Get.find<SyncController>().salesChanged.value++;
    return true;
  }

  /// Shows what is already known, then fills in cashier and shop details.
  Future<void> openSale(SaleData data) async {
    sale.value = data;
    final int? id = data.id;
    if (id == null) return;
    await apiService.getRequest(
      url: ApiUrl.saleDetail(id),
      onSuccess: (json) {
        // Another bill may have been opened while this one was loading.
        if (sale.value?.id == id) {
          sale.value = SaleData.fromJson(json['response']);
        }
      },
      onError: (_) {},
    );
  }

  Future<void> printReceipt() => _receipt(ReceiptService.printReceipt);

  Future<void> shareReceipt() => _receipt(ReceiptService.shareReceipt);

  Future<void> _receipt(ReceiptAction action) async {
    final SaleData? data = sale.value;
    if (data == null || isPrinting.value) return;
    isPrinting.value = true;
    try {
      await action(data, data.shop ?? catalog.shop, catalog.settings);
    } catch (e) {
      showError(msg: 'The receipt could not be opened. Try again.');
    }
    isPrinting.value = false;
  }
}
