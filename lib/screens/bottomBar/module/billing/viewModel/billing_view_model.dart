import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/base_controller.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/logger.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/tax_engine.dart';
import 'package:retail_shop/util/user_details.dart';
import 'package:uuid/uuid.dart';

class BillingViewModel extends BaseController {
  final CatalogController catalog = Get.find();
  final SyncController sync = Get.find();
  final AuthenticationViewModel _auth = Get.find();
  final UserDetails _userDetails = UserDetails();

  /// Product picker
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocus = FocusNode();
  final RxString search = ''.obs;
  final RxnInt categoryId = RxnInt();

  /// On a phone the products and the bill share the screen.
  final RxBool isBillShown = false.obs;

  /// Current bill
  final RxList<CartItem> cart = <CartItem>[].obs;
  final Rxn<CustomerData> customer = Rxn<CustomerData>();
  final RxDouble discountPercent = 0.0.obs;
  final RxString discountReason = ''.obs;
  final RxList<HeldBill> heldBills = <HeldBill>[].obs;

  /// Payment
  final Rx<TenderType> method = TenderType.cash.obs;
  final RxBool isSplit = false.obs;
  final RxInt cashReceived = 0.obs;
  final RxMap<TenderType, int> split = <TenderType, int>{}.obs;
  final TextEditingController cashController = TextEditingController();
  final TextEditingController referenceController = TextEditingController();
  final Map<TenderType, TextEditingController> splitControllers = {
    for (final TenderType t in TenderType.values) t: TextEditingController(),
  };
  final RxBool isSaving = false.obs;
  final RxnString paymentError = RxnString();

  String _txnId = const Uuid().v4();

  @override
  void onInit() {
    super.onInit();
    _loadHeldBills();
    // Trying the same bill again must reuse the id so it cannot be posted
    // twice. Once the bill changes it is a different sale and needs a new one.
    everAll([
      cart,
      customer,
      discountPercent,
    ], (_) => _txnId = const Uuid().v4());
  }

  Future<void> _loadHeldBills() async {
    try {
      heldBills.value = parseList(
        await _userDetails.getHeldBills,
        HeldBill.fromJson,
      );
    } catch (e) {
      logger('Held bills could not be read: $e');
    }
  }

  // ---------------------------------------------------------------- totals

  TaxResult get totals {
    final List<TaxLine> lines = cart.map((e) => e.taxLine).toList();
    final String shopState = catalog.shop?.stateCode ?? '24';
    final String gstin = customer.value?.gstin ?? '';
    return TaxEngine.calculate(
      items: lines,
      billDiscount: TaxEngine.percentOf(
        TaxEngine.subtotal(lines),
        discountPercent.value,
      ),
      gstScheme: catalog.settings.gstScheme,
      priceMode: catalog.settings.priceMode,
      shopState: shopState,
      placeOfSupply: gstin.length >= 2 ? gstin.substring(0, 2) : shopState,
      roundOffEnabled: catalog.settings.roundOffEnabled,
    );
  }

  // ------------------------------------------------------------------ cart

  int quantityInCart(int productId) =>
      cart
          .firstWhereOrNull((e) => e.productId == productId)
          ?.quantityMilli ??
      0;

  /// The shop setting says whether stock may go below zero.
  bool _isStockEnough(int productId, int quantityMilli) {
    final ProductData? product = catalog.productById(productId);
    if (product == null ||
        catalog.settings.allowNegativeStock ||
        quantityMilli <= product.stockMilli) {
      return true;
    }
    showError(
      msg:
          product.isOutOfStock
              ? '${product.name} is out of stock'
              : 'Only ${Quantity.format(product.stockMilli)} ${product.unitCode} of ${product.name} left',
    );
    return false;
  }

  bool addProduct(ProductData product) {
    final CartItem? item = cart.firstWhereOrNull(
      (e) => e.productId == product.id,
    );
    if (item != null) return setQuantity(item, item.quantityMilli + 1000);
    if (!_isStockEnough(product.id, 1000)) return false;
    cart.add(CartItem.fromProduct(product));
    return true;
  }

  bool setQuantity(CartItem item, int quantityMilli) {
    if (quantityMilli <= 0) {
      cart.remove(item);
      return true;
    }
    if (!item.allowFractional && quantityMilli % 1000 != 0) {
      showError(msg: '${item.name} is sold in whole ${item.unitCode} only');
      return false;
    }
    // Lowering a quantity is always fine, even if stock has since dropped.
    if (quantityMilli > item.quantityMilli &&
        !_isStockEnough(item.productId, quantityMilli)) {
      return false;
    }
    item.quantityMilli = quantityMilli;
    cart.refresh();
    return true;
  }

  /// For the camera and for USB scanners, which type the code then press Enter.
  Future<void> addByCode(String code) async {
    if (code.trim().isEmpty) return;
    ProductData? product = catalog.findByCode(code);
    product ??= await _lookup(code.trim());
    if (product != null && addProduct(product)) {
      isBillShown.value = true;
    }
    clearSearch();
  }

  /// API calling for a code missing from the saved catalogue, e.g. a new product
  Future<ProductData?> _lookup(String code) async {
    ProductData? product;
    await apiService.getRequest(
      url: ApiUrl.productLookup,
      query: {'barcode': code},
      onSuccess:
          (data) => product = ProductData.fromJson(data['response']['product']),
      onError: (msg) => showError(msg: msg),
      onNetworkError: () => showError(msg: 'No product with code $code'),
    );
    return product;
  }

  /// Enter in the search box: a scanned code, or the only match.
  Future<void> submitSearch() async {
    final String query = search.value.trim();
    if (query.isEmpty) return;
    final List<ProductData> matches = catalog.search(query);
    if (catalog.findByCode(query) != null || matches.isEmpty) {
      await addByCode(query);
    } else if (matches.length == 1 && addProduct(matches.first)) {
      clearSearch();
    }
    searchFocus.requestFocus();
  }

  void clearSearch() {
    searchController.clear();
    search.value = '';
  }

  /// Null when accepted, otherwise the reason.
  String? setDiscount(double percent, String reason) {
    final double limit = catalog.discountLimit;
    if (percent < 0 || percent > 100) return 'Enter a value from 0 to 100';
    if (percent > limit) {
      return 'Your limit as ${catalog.role.label.toLowerCase()} is ${Quantity.format((limit * 1000).round())}%';
    }
    discountPercent.value = percent;
    discountReason.value = percent == 0 ? '' : reason.trim();
    return null;
  }

  void clearBill() {
    cart.clear();
    customer.value = null;
    discountPercent.value = 0;
    discountReason.value = '';
    isBillShown.value = false;
  }

  // ------------------------------------------------------------ held bills

  Future<void> holdBill() async {
    if (cart.isEmpty) return;
    heldBills.add(
      HeldBill(
        heldAt: DateTime.now(),
        customer: customer.value,
        items: cart.toList(),
        discountPercent: discountPercent.value,
        discountReason: discountReason.value,
        total: totals.finalAmount,
      ),
    );
    clearBill();
    await _saveHeldBills();
    showSnack(msg: 'Bill put on hold');
  }

  /// The bill on screen, if any, is put on hold in exchange.
  Future<void> recallBill(HeldBill bill) async {
    heldBills.remove(bill);
    if (cart.isNotEmpty) await holdBill();
    cart.assignAll(bill.items);
    customer.value = bill.customer;
    discountPercent.value = bill.discountPercent;
    discountReason.value = bill.discountReason;
    isBillShown.value = true;
    await _saveHeldBills();
  }

  Future<void> deleteHeldBill(HeldBill bill) async {
    heldBills.remove(bill);
    await _saveHeldBills();
  }

  Future<void> _saveHeldBills() =>
      _userDetails.saveHeldBills(heldBills.map((e) => e.toJson()).toList());

  // --------------------------------------------------------------- payment

  void startPayment() {
    method.value = TenderType.cash;
    isSplit.value = false;
    paymentError.value = null;
    setCashReceived(totals.finalAmount);
    referenceController.clear();
    split.clear();
    for (final TextEditingController c in splitControllers.values) {
      c.clear();
    }
  }

  void setCashReceived(int paise) {
    cashReceived.value = paise;
    cashController.text = Money.input(paise);
  }

  int get splitTotal => split.values.fold(0, (sum, e) => sum + e);

  /// Exact amount, then the notes a customer is likely to hand over.
  List<int> get cashSuggestions {
    final int total = totals.finalAmount;
    return {
      total,
      for (final int note in [10000, 50000, 200000])
        (total + note - 1) ~/ note * note,
    }.toList();
  }

  /// Why the credit part cannot be taken, or null. The server also checks the
  /// customer's running balance, which the API does not tell us.
  String? _creditProblem(int amount) {
    final CustomerData? c = customer.value;
    if (c == null) return 'Choose a customer to sell on credit';
    if (!c.allowsCredit) return '${c.name} has no credit limit set';
    if (c.creditLimit != null && amount > c.creditLimit!) {
      return 'This is above the ${Money.short(c.creditLimit!)} credit limit of ${c.name}';
    }
    return null;
  }

  /// Checks the payment and returns the tenders, or sets [paymentError].
  List<SaleTenderData>? _tenders() {
    final int total = totals.finalAmount;
    final String reference = referenceController.text.trim();
    String? error;
    final List<SaleTenderData> tenders;
    if (total <= 0) {
      paymentError.value = 'The bill total must be more than zero';
      return null;
    }
    if (isSplit.value) {
      tenders = [
        for (final MapEntry<TenderType, int> e in split.entries)
          if (e.value > 0)
            SaleTenderData(
              method: e.key,
              amount: e.value,
              referenceNote:
                  e.key == TenderType.upi || e.key == TenderType.card
                      ? reference
                      : null,
            ),
      ];
      if (splitTotal != total) {
        error =
            splitTotal < total
                ? '${Money.format(total - splitTotal)} still to be paid'
                : 'The parts are ${Money.format(splitTotal - total)} more than the bill';
      }
    } else {
      // The server wants the bill amount, not the cash handed over.
      tenders = [
        SaleTenderData(
          method: method.value,
          amount: total,
          referenceNote:
              method.value == TenderType.cash
                  ? 'Cash received ${Money.format(cashReceived.value)}'
                  : reference,
        ),
      ];
      if (method.value == TenderType.cash && cashReceived.value < total) {
        error = 'Cash received is less than the bill';
      }
    }
    final int credit = tenders
        .where((e) => e.method == TenderType.credit)
        .fold(0, (sum, e) => sum + e.amount);
    if (credit > 0) error ??= _creditProblem(credit);
    paymentError.value = error;
    return error == null ? tenders : null;
  }

  /// API calling for post the sale. With no answer from the server the bill is
  /// saved here and sent later under the same transaction id.
  Future<void> completeSale() async {
    if (isSaving.value || cart.isEmpty) return;
    removeUnFocusManager();
    final List<SaleTenderData>? tenders = _tenders();
    if (tenders == null) return;
    isSaving.value = true;

    final TaxResult result = totals;
    final PendingSale sale = PendingSale(
      clientTxnId: _txnId,
      createdAt: DateTime.now(),
      shopId: _auth.authModel.value.shop?.id,
      counterCode: await _userDetails.getCounterCode,
      customerId: customer.value?.id,
      customerName: customer.value?.name ?? AppString.walkInCustomer,
      items: cart.toList(),
      discountPercent: discountPercent.value,
      discountReason: discountReason.value,
      tenders: tenders,
      finalAmount: result.finalAmount,
    );

    await apiService.postRequest(
      url: ApiUrl.sales,
      params: sale.toSaleApi(),
      header: {'Idempotency-Key': sale.clientTxnId},
      onSuccess: (data) {
        _finish(SaleData.fromJson(data['response']['sale']), sale);
        sync.salesChanged.value++;
      },
      onError: (msg) => paymentError.value = msg,
      onNetworkError: () async {
        if (tenders.any((e) => e.method == TenderType.credit)) {
          paymentError.value =
              'Credit sales need a connection. Try again, or take another payment.';
          return;
        }
        try {
          await sync.addPending(sale);
        } catch (e) {
          sync.pending.remove(sale);
          paymentError.value =
              'The bill could not be saved on this device. Free some storage and try again.';
          return;
        }
        _finish(_localSale(sale, result), sale);
      },
    );
    isSaving.value = false;
  }

  void _finish(SaleData saved, PendingSale sale) {
    saved.customer ??= customer.value;
    catalog.reduceStock(sale.items);
    Get.offNamed(SaleDetailView.saleDetailView, arguments: saved);
    clearBill();
  }

  /// Receipt for a bill the server has not numbered yet.
  SaleData _localSale(PendingSale sale, TaxResult r) => SaleData(
    subtotal: r.subtotal,
    discountAmount: r.discount,
    discountPercentage: sale.discountPercent,
    discountReason: sale.discountReason,
    taxableAmount: r.taxable,
    cgstAmount: r.cgst,
    sgstAmount: r.sgst,
    igstAmount: r.igst,
    roundOff: r.roundOff,
    finalAmount: r.finalAmount,
    createdAt: sale.createdAt,
    tenders: sale.tenders,
    customer: customer.value,
    cashierName: _auth.authModel.value.user?.name,
    shop: catalog.shop,
    items: [
      for (int i = 0; i < sale.items.length; i++)
        SaleItemData(
          productId: sale.items[i].productId,
          productName: sale.items[i].name,
          hsnSac: sale.items[i].hsnSac,
          unitCode: sale.items[i].unitCode,
          quantityMilli: sale.items[i].quantityMilli,
          unitPrice: sale.items[i].unitPrice,
          discountAmount: r.lines[i].discount,
          taxableAmount: r.lines[i].taxable,
          taxRate: sale.items[i].taxRate,
          taxAmount: r.lines[i].total - r.lines[i].taxable,
          totalAmount: r.lines[i].total,
        ),
    ],
  );
}
