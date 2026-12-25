import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/services/receipt_service.dart';
import 'package:retail_shop/util/base_controller.dart';

class SalesViewModel extends BaseController {
  final CatalogController catalog = Get.find();
  final SyncController sync = Get.find();
  final Rxn<DateTime> date = Rxn<DateTime>();
  final Rxn<SaleData> sale = Rxn<SaleData>();
  final RxBool isPrinting = false.obs;

  late final PagedLoader<SaleData> sales = PagedLoader(
    url: ApiUrl.sales,
    query:
        () => {
          if (date.value != null)
            'business_date': dateFormat.format(date.value!),
        },
    parse: (json) {
      final SaleModel model = SaleModel.fromJson(json);
      return (data: model.data, lastPage: model.lastPage, total: model.total);
    },
  );

  @override
  void onInit() {
    super.onInit();
    sales.reload();
    ever(sync.salesChanged, (_) => sales.reload());
  }

  @override
  void onClose() {
    sales.dispose();
    super.onClose();
  }

  void selectDate(DateTime? day) {
    date.value = day;
    sales.reload();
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
