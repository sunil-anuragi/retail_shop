import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/discount_approval_model.dart';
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

  /// Stands for the "Most sold" filter among the category ids.
  static const int mostSold = -1;
  static const int _mostSoldSize = 20;

  /// Bills each product was on, counted on this device.
  final RxMap<int, int> soldCounts = <int, int>{}.obs;

  /// On a phone the products and the bill share the screen.
  final RxBool isBillShown = false.obs;

  /// Current bill
  final RxList<CartItem> cart = <CartItem>[].obs;
  final Rxn<CustomerData> customer = Rxn<CustomerData>();
  final RxDouble discountPercent = 0.0.obs;
  final RxString discountReason = ''.obs;
  final Rxn<DiscountApproval> approval = Rxn<DiscountApproval>();
  final RxList<HeldBill> heldBills = <HeldBill>[].obs;

  /// Payment
  final Rx<TenderType> method = TenderType.cash.obs;
  final RxBool isSplit = false.obs;

  /// Null while the customer pays the exact amount.
  final RxnInt cashReceived = RxnInt();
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
    _heldBillsReady;
    _soldCountsReady;
    // Trying the same bill again must reuse the id so it cannot be posted
    // twice. Once the bill changes it is a different sale and needs a new one.
    everAll([
      cart,
      customer,
      discountPercent,
    ], (_) => _txnId = const Uuid().v4());
    // What was wrong may be solved now.
    everAll([
      cart,
      customer,
      discountPercent,
      cashReceived,
      split,
    ], (_) => paymentError.value = null);
  }

  /// Resolves once saved bills are in memory; nothing may write before that.
  late final Future<void> _heldBillsReady = _loadHeldBills();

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

  late final Future<void> _soldCountsReady = _loadSoldCounts();

  Future<void> _loadSoldCounts() async {
    try {
      soldCounts.value = await _userDetails.getSoldCounts;
    } catch (e) {
      logger('Sold counts could not be read: $e');
    }
  }

  /// Only a shortcut on the billing screen, so a failure never stops a sale.
  Future<void> _countSold(List<CartItem> items) async {
    try {
      await _soldCountsReady;
      for (final CartItem item in items) {
        soldCounts[item.productId] = (soldCounts[item.productId] ?? 0) + 1;
      }
      await _userDetails.saveSoldCounts(soldCounts);
    } catch (e) {
      logger('Sold counts could not be saved: $e');
    }
  }

  /// Categories for the billing screen, "Most sold" first once there are any.
  List<CategoryData> get filters => [
    if (soldCounts.isNotEmpty) CategoryData(id: mostSold, name: 'Most sold'),
    ...catalog.categories,
  ];

  List<ProductData> get shownProducts {
    if (categoryId.value != mostSold) {
      return catalog.search(search.value, categoryId: categoryId.value);
    }
    final List<ProductData> products =
        catalog
            .search(search.value)
            .where((e) => soldCounts.containsKey(e.id))
            .toList()
          ..sort((a, b) => soldCounts[b.id]!.compareTo(soldCounts[a.id]!));
    return products.take(_mostSoldSize).toList();
  }

  // ---------------------------------------------------------------- totals

  TaxResult get totals {
    final List<TaxLine> lines = cart.map((e) => e.taxLine).toList();
    final String shopState = catalog.shop?.stateCode ?? '24';
    final String gstin = customer.value?.gstin ?? '';
    return TaxEngine.calculate(
      items: lines,
      billDiscount: _billDiscount(TaxEngine.subtotal(lines)),
      gstScheme: catalog.settings.gstScheme,
      priceMode: catalog.settings.priceMode,
      shopState: shopState,
      placeOfSupply: gstin.length >= 2 ? gstin.substring(0, 2) : shopState,
      roundOffEnabled: catalog.settings.roundOffEnabled,
    );
  }

  /// Never above the limit, not even by the rounding of a paisa: 5% of ₹275.30
  /// rounds up to 5.002%, and older servers refuse that.
  int _billDiscount(int subtotal) {
    int discount = TaxEngine.percentOf(subtotal, discountPercent.value);
    final double limit = catalog.discountLimit;
    if (discountPercent.value > limit) return discount;
    while (discount > 0 && discount / subtotal * 100 > limit) {
      discount--;
    }
    return discount;
  }

  /// The percentage from which the server arrives at exactly [r]'s discount.
  double _discountPercentFor(TaxResult r) =>
      r.discount == TaxEngine.percentOf(r.subtotal, discountPercent.value)
          ? discountPercent.value
          : r.discount * 100 / r.subtotal;

  // ------------------------------------------------------------------ cart

  CartItem? cartItem(int productId) =>
      cart.firstWhereOrNull((e) => e.productId == productId);

  int quantityInCart(int productId) => cartItem(productId)?.quantityMilli ?? 0;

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
              ? '@name is out of stock'.trParams({'name': product.name})
              : 'Only @quantity of @name left'.trParams({
                'quantity':
                    '${Quantity.format(product.stockMilli)} ${product.unitCode}',
                'name': product.name,
              }),
    );
    return false;
  }

  bool addProduct(ProductData product) {
    // The bill being posted is cleared when it is done.
    if (isSaving.value) return false;
    final CartItem? item = cartItem(product.id);
    if (item != null) return setQuantity(item, item.quantityMilli + 1000);
    if (!_isStockEnough(product.id, 1000)) return false;
    cart.add(CartItem.fromProduct(product));
    return true;
  }

  bool setQuantity(CartItem item, int quantityMilli) {
    if (quantityMilli <= 0) {
      cart.remove(item);
      if (cart.isEmpty) isBillShown.value = false;
      return true;
    }
    if (!item.allowFractional && quantityMilli % 1000 != 0) {
      showError(
        msg: '@name is sold in whole @unit only'.trParams({
          'name': item.name,
          'unit': item.unitCode,
        }),
      );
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
  /// The line to show for the added product, or null when nothing was added.
  Future<String?> addByCode(String code) async {
    if (code.trim().isEmpty) return null;
    ProductData? product = catalog.findByCode(code);
    product ??= await _lookup(code.trim());
    clearSearch();
    if (product == null || !addProduct(product)) return null;
    return '@name added (@quantity)'.trParams({
      'name': product.name,
      'quantity': Quantity.format(quantityInCart(product.id)),
    });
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
      onNetworkError:
          () => showError(
            msg: 'No product with code @code'.trParams({'code': code}),
          ),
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

  bool isAboveLimit(double percent) => percent > catalog.discountLimit;

  /// True until a manager has allowed the discount now on the bill.
  bool get needsApproval {
    final DiscountApproval? a = approval.value;
    return isAboveLimit(discountPercent.value) &&
        (a == null || a.isExpired || a.percent < discountPercent.value);
  }

  /// API calling for a manager's PIN, which allows a discount above the limit.
  /// Null when accepted, otherwise the reason.
  Future<String?> approveDiscount(
    double percent,
    String reason,
    String pin,
  ) async {
    String? error;
    await apiService.postRequest(
      url: ApiUrl.approveDiscount,
      params: {
        'pin': pin,
        'discount_percentage': percent,
        if (reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      onSuccess: (data) {
        approval.value = DiscountApproval.fromJson(data['response'], percent);
        discountPercent.value = percent;
        discountReason.value = reason.trim();
      },
      onError: (msg) => error = msg,
      onNetworkError: () => error = 'Approval needs a connection. Try again.',
      onUnavailable:
          () => error = 'The server is busy. Wait a minute, then try again.',
    );
    return error;
  }

  /// Null when accepted, otherwise the reason.
  String? setDiscount(double percent, String reason) {
    final double limit = catalog.discountLimit;
    if (percent < 0 || percent > 100) return 'Enter a value from 0 to 100';
    if (percent > limit) {
      return 'Your limit as @role is @percent%'.trParams({
        'role': catalog.role.label.tr.toLowerCase(),
        'percent': Quantity.format((limit * 1000).round()),
      });
    }
    discountPercent.value = percent;
    discountReason.value = percent == 0 ? '' : reason.trim();
    approval.value = null;
    return null;
  }

  void clearBill() {
    cart.clear();
    customer.value = null;
    discountPercent.value = 0;
    discountReason.value = '';
    approval.value = null;
    isBillShown.value = false;
    _resetPayment();
  }

  // ------------------------------------------------------------ held bills

  Future<void> holdBill() async {
    await _heldBillsReady;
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
    approval.value = null;
    _resetPayment();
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

  void _resetPayment() {
    method.value = TenderType.cash;
    isSplit.value = false;
    paymentError.value = null;
    setCashReceived(null);
    referenceController.clear();
    split.clear();
    for (final TextEditingController c in splitControllers.values) {
      c.clear();
    }
  }

  void setCashReceived(int? paise) {
    cashReceived.value = paise;
    cashController.text = paise == null ? '' : Money.input(paise);
  }

  /// Cash to give back, below zero when it is not enough.
  int get change {
    final int total = totals.finalAmount;
    return (cashReceived.value ?? total) - total;
  }

  int get splitTotal => split.values.fold(0, (sum, e) => sum + e);

  /// The notes a customer is likely to hand over for this bill.
  List<int> get cashSuggestions {
    final int total = totals.finalAmount;
    return {
      for (final int note in [10000, 50000, 200000])
        (total + note - 1) ~/ note * note,
    }.where((e) => e > total).toList();
  }

  /// Why the credit part cannot be taken, or null. The server also checks the
  /// customer's running balance, which the API does not tell us.
  String? _creditProblem(int amount) {
    final CustomerData? c = customer.value;
    if (c == null) return 'Choose a customer to sell on credit';
    if (!c.allowsCredit) {
      return '@name has no credit limit set'.trParams({'name': c.name});
    }
    if (c.creditLimit != null && amount > c.creditLimit!) {
      return 'This is above the @amount credit limit of @name'.trParams({
        'amount': Money.short(c.creditLimit!),
        'name': c.name,
      });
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
                ? '@amount still to be paid'.trParams({
                  'amount': Money.format(total - splitTotal),
                })
                : 'The parts are @amount more than the bill'.trParams({
                  'amount': Money.format(splitTotal - total),
                });
      }
    } else {
      // The server wants the bill amount, not the cash handed over.
      tenders = [
        SaleTenderData(
          method: method.value,
          amount: total,
          referenceNote:
              method.value == TenderType.cash
                  ? 'Cash received ${Money.format(total + change)}'
                  : reference,
        ),
      ];
      if (method.value == TenderType.cash && change < 0) {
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
    if (needsApproval) {
      paymentError.value =
          'The discount needs a manager PIN. Tap the discount.';
      return;
    }
    final List<SaleTenderData>? tenders = _tenders();
    if (tenders == null) return;
    isSaving.value = true;
    try {
      await _postSale(tenders);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _postSale(List<SaleTenderData> tenders) async {
    final TaxResult result = totals;
    final PendingSale sale = PendingSale(
      clientTxnId: _txnId,
      createdAt: DateTime.now(),
      shopId: _auth.authModel.value.shop?.id,
      counterCode: await _userDetails.getCounterCode,
      customerId: customer.value?.id,
      customerName: customer.value?.name ?? AppString.walkInCustomer,
      items: cart.toList(),
      discountPercent: _discountPercentFor(result),
      discountReason: discountReason.value,
      tenders: tenders,
      finalAmount: result.finalAmount,
    );

    await apiService.postRequest(
      url: ApiUrl.sales,
      params: {
        ...sale.toApi(),
        if (approval.value != null) 'approval_token': approval.value!.token,
      },
      header: {'Idempotency-Key': sale.clientTxnId},
      onSuccess: (data) {
        _finish(SaleData.fromJson(data['response']['sale']), sale);
        sync.salesChanged.value++;
      },
      onError: (msg) async {
        paymentError.value = msg;
        if (await _updatePrices()) {
          paymentError.value =
              'Prices have changed since this bill was started. The bill now has the new prices. Check the total and take payment again.';
        }
      },
      onNetworkError: () async {
        if (tenders.any((e) => e.method == TenderType.credit)) {
          paymentError.value =
              'Credit sales need a connection. Try again, or take another payment.';
          return;
        }
        // The approval would run out before the bill could be sent.
        if (approval.value != null) {
          paymentError.value =
              'This discount needs a connection. Try again, or lower it to your own limit.';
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
  }

  /// Puts today's prices on the bill. A cashier's bill at an old price is
  /// refused by the server. True when anything changed.
  Future<bool> _updatePrices() async {
    await catalog.refreshReference();
    bool isChanged = false;
    final List<CartItem> items = [
      for (final CartItem item in cart)
        if (catalog.productById(item.productId) case final ProductData p
            when p.sellingPrice != item.unitPrice || p.taxRate != item.taxRate)
          CartItem.fromProduct(p)..quantityMilli = item.quantityMilli
        else
          item,
    ];
    for (int i = 0; i < items.length; i++) {
      isChanged = isChanged || !identical(items[i], cart[i]);
    }
    if (isChanged) cart.assignAll(items);
    return isChanged;
  }

  void _finish(SaleData saved, PendingSale sale) {
    saved.customer ??= customer.value;
    catalog.reduceStock(sale.items);
    _countSold(sale.items);
    final bool isCash = !isSplit.value && method.value == TenderType.cash;
    final int cash = cashReceived.value ?? saved.finalAmount;
    Get.toNamed(
      SaleDetailView.saleDetailView,
      arguments: saved,
      parameters: {
        SaleDetailView.changeKey: '${isCash ? cash - saved.finalAmount : 0}',
      },
    );
    clearBill();
  }

  /// Receipt for a bill the server has not numbered yet.
  SaleData _localSale(PendingSale sale, TaxResult r) => SaleData(
    subtotal: r.subtotal,
    discountAmount: r.discount,
    discountPercentage: discountPercent.value,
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
