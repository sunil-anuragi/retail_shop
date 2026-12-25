import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/drawer/purchase/model/purchase_model.dart';
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/save_controller.dart';

class PurchaseViewModel extends SaveController with ListSearch {
  final CatalogController catalog = Get.find();

  late final PagedLoader<PurchaseData> purchases = PagedLoader(
    url: ApiUrl.purchases,
    query: () => searchQuery,
    parse: (json) => parsePage(json, PurchaseData.fromJson),
  );

  /// The purchase being entered.
  final Rxn<SupplierData> supplier = Rxn<SupplierData>();
  final RxList<PurchaseLine> lines = <PurchaseLine>[].obs;

  int get subtotal => lines.fold(0, (sum, e) => sum + e.subtotal);
  int get total => lines.fold(0, (sum, e) => sum + e.total);

  @override
  void onInit() {
    super.onInit();
    purchases.reload();
    reloadOnSearch(purchases);
  }

  @override
  void onClose() {
    purchases.dispose();
    super.onClose();
  }

  void startPurchase() {
    supplier.value = null;
    lines.clear();
  }

  /// A product appears once: entering it again replaces its line.
  void setLine(PurchaseLine line) {
    final int at = lines.indexWhere((e) => e.product.id == line.product.id);
    at < 0 ? lines.add(line) : lines[at] = line;
  }

  /// API calling for one purchase with its items
  Future<PurchaseData?> getPurchase(int id) async {
    PurchaseData? purchase;
    await apiService.getRequest(
      url: ApiUrl.purchase(id),
      onSuccess: (data) => purchase = PurchaseData.fromJson(data['response']),
      onError: (msg) => showError(msg: msg),
    );
    return purchase;
  }

  /// API calling for post the purchase; closes the form
  Future<void> submit({
    required String invoiceNumber,
    required DateTime invoiceDate,
    required int paidAmount,
    required PaymentMethod method,
  }) async {
    if (supplier.value == null) return showError(msg: 'Choose a supplier');
    if (lines.isEmpty) return showError(msg: 'Add what was bought');
    if (paidAmount > total) {
      return showError(
        msg: 'Paid is more than the bill of @amount'.trParams({
          'amount': Money.format(total),
        }),
      );
    }
    final reply = await save(ApiUrl.purchases, {
      'supplier_id': supplier.value!.id,
      'invoice_number': invoiceNumber,
      'invoice_date': dateFormat.format(invoiceDate),
      'paid_amount': paidAmount,
      'payment_method': method.code,
      'items': [for (final e in lines) e.toJson()],
    });
    if (reply == null) return;
    closeScreen();
    showSnack(msg: 'Purchase saved and stock added');
    purchases.reload();
    catalog.refreshReference();
  }
}
