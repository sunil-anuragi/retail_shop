import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/api_status_type.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_return_model.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/save_controller.dart';

/// Takes back items of one bill. Manager and owner only.
class SaleReturnViewModel extends SaveController {
  SaleReturnViewModel(this.sale);

  final SaleData sale;
  final Rx<ApiStatus<List<ReturnLine>>> lines =
      ApiStatus(data: <ReturnLine>[]).obs;
  final RxBool isCredit = false.obs;

  int get refund => lines.value.data.fold(0, (sum, e) => sum + e.refund);

  @override
  void onInit() {
    super.onInit();
    loadLines();
  }

  /// API calling for earlier returns, so nothing is taken back twice
  Future<void> loadLines() async {
    lines.value = ApiStatus(data: [], apiStatusType: ApiStatusType.loading);
    await apiService.getRequest(
      url: ApiUrl.saleReturns(sale.id!),
      onSuccess: (data) {
        final List<SaleReturnData> earlier = parseList(
          data['response']['data'],
          SaleReturnData.fromJson,
        );
        int left(SaleItemData item) => earlier.fold(
          item.quantityMilli,
          (sum, e) => sum - (e.quantities[item.id] ?? 0),
        );
        lines.value = ApiStatus(
          data: [
            for (final SaleItemData item in sale.items)
              if (left(item) > 0) ReturnLine(item, left(item)),
          ],
        );
      },
      onError:
          (msg) =>
              lines.value = ApiStatus(
                data: [],
                apiStatusType: ApiStatusType.error,
                errorMsg: msg,
              ),
    );
  }

  void setQuantity(ReturnLine line, int milli) {
    line.quantityMilli = milli;
    lines.refresh();
  }

  void setDamaged(ReturnLine line, bool isDamaged) {
    line.isDamaged = isDamaged;
    lines.refresh();
  }

  /// API calling for post the return; closes the screen when it is saved
  Future<void> submit(String reason) async {
    final List<ReturnLine> chosen =
        lines.value.data.where((e) => e.quantityMilli > 0).toList();
    if (chosen.isEmpty) return showError(msg: 'Choose what is being returned');
    final Map<String, dynamic>? reply = await save(
      ApiUrl.saleReturns(sale.id!),
      {
        'refund_method': isCredit.value ? 'customer_credit' : 'cash',
        'reason': reason,
        'items': [
          for (final ReturnLine e in chosen)
            {
              'sale_item_id': e.item.id,
              'quantity': e.quantityMilli / 1000,
              'disposition': e.isDamaged ? 'damaged' : 'restock',
            },
        ],
      },
    );
    if (reply == null) return;
    final SaleReturnData done = SaleReturnData.fromJson(reply);
    closeScreen(true);
    showSnack(
      msg:
          isCredit.value
              ? '@amount taken off what @name owes'.trParams({
                'amount': Money.format(done.refundAmount),
                'name': sale.customerName,
              })
              : 'Give back @amount in cash'.trParams({
                'amount': Money.format(done.refundAmount),
              }),
    );
    Get.find<CatalogController>().refreshReference();
    Get.find<SyncController>().salesChanged.value++;
  }
}
