import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sale_return_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/audit/viewModel/audit_view_model.dart';
import 'package:retail_shop/screens/drawer/expense/viewModel/expense_view_model.dart';
import 'package:retail_shop/screens/drawer/gst/viewModel/gst_view_model.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/viewModel/ledger_view_model.dart';
import 'package:retail_shop/screens/drawer/purchase/model/purchase_model.dart';
import 'package:retail_shop/screens/drawer/purchase/viewModel/purchase_view_model.dart';
import 'package:retail_shop/screens/drawer/setting/viewModel/setting_view_model.dart';
import 'package:retail_shop/screens/drawer/shift/viewModel/shift_view_model.dart';
import 'package:retail_shop/screens/drawer/summary/viewModel/summary_view_model.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Works through the management screens against a real backend. Posts many real
/// entries, so use it on a test database only, as the shop owner:
/// see the header of live_api_test.dart, with --dart-define=LIVE_WRITE=true.
const String _url = String.fromEnvironment('LIVE_URL');
const String _email = String.fromEnvironment('LIVE_EMAIL');
const String _password = String.fromEnvironment('LIVE_PASSWORD');
const bool _canWrite = bool.fromEnvironment('LIVE_WRITE');

void main() {
  /// Waits for a list or report that loads on its own.
  Future<void> until(bool Function() isDone) async {
    for (int i = 0; i < 100 && !isDone(); i++) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    expect(isDone(), isTrue);
  }

  test(
    'a day of shop management',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      // The test binding answers every request with 400 otherwise.
      HttpOverrides.global = null;
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/connectivity'),
            (_) async => ['wifi'],
          );
      Get.testMode = true;
      ApiUrl.setBaseUrl(_url);
      final auth = Get.put(AuthenticationViewModel());
      await apiService.postRequest(
        url: ApiUrl.login,
        params: {
          'email': _email,
          'password': _password,
          'device_name': 'live-test',
        },
        onSuccess:
            (d) =>
                auth.authModel.value = AuthenticationModel.fromJson(
                  d['response'],
                ),
        onError: (msg) => fail(msg),
      );
      final catalog = Get.put(CatalogController());
      await catalog.load();
      await Get.put(SyncController()).ready;
      Get.put(BottomBarViewModel());
      final String tag = const Uuid().v4().substring(0, 8);

      final shifts = Get.put(ShiftViewModel());
      expect(await shifts.openShift(50000), isTrue);
      await until(() => shifts.current != null);
      final int expected = shifts.current!.expectedCash;

      // A new product, bought from a new supplier.
      final products = Get.put(ProductViewModel());
      Map<String, dynamic> form(int price, {bool isActive = true}) => {
        'name': 'Soap $tag',
        'sku': tag,
        'category_id': null,
        'unit_id': catalog.units.first.id,
        'tax_category_id': catalog.taxCategories.last.id,
        'hsn_sac': null,
        'selling_price': price,
        'purchase_cost': 3000,
        'reorder_level': 1.5,
        'is_active': isActive,
        'barcodes': ['B$tag'],
      };
      await products.saveProduct(null, {...form(5000), 'opening_stock': 4});
      await until(() => catalog.findByCode('B$tag') != null);
      ProductData product() => catalog.findByCode('B$tag')!;
      expect(product().stockMilli, 4000);
      expect(await products.adjustStock(product(), -1000, 'Broken'), isTrue);

      final suppliers = Get.put(SupplierViewModel());
      await suppliers.saveSupplier(null, {
        'name': 'Supplier $tag',
        'opening_balance': 10000,
      });
      suppliers.search.value = 'Supplier $tag';
      await until(() => suppliers.suppliers.status.value.data.length == 1);
      final supplier = suppliers.suppliers.status.value.data.single;
      final purchases = Get.put(PurchaseViewModel());
      purchases.supplier.value = supplier;
      purchases.setLine(
        PurchaseLine(
          product: product(),
          quantityMilli: 10000,
          unitCost: 3000,
          taxRate: product().taxRate,
        ),
      );
      final int bill = purchases.total;
      await purchases.submit(
        invoiceNumber: 'I-$tag',
        invoiceDate: DateTime.now(),
        paidAmount: 1000,
        method: PaymentMethod.upi,
      );
      await until(() => product().stockMilli == 13000);
      final owed = Get.put(
        LedgerViewModel(LedgerParty(ApiUrl.suppliers, supplier.id, '')),
      );
      await until(() => owed.balance.value != null);
      expect(owed.balance.value, 10000 + bill - 1000);
      expect(await owed.pay(5000, PaymentMethod.bankTransfer, 'N1'), isTrue);
      expect(owed.balance.value, 10000 + bill - 6000);

      // Sold twice: one bill is partly returned, the other is void.
      final sales = Get.put(SalesViewModel());
      final billing = Get.put(BillingViewModel());
      Future<SaleData> sell(int milli) async {
        billing.addProduct(product());
        billing.setQuantity(billing.cart.single, milli);
        billing.cashReceived.value = 10000000;
        await billing.completeSale();
        expect(billing.paymentError.value, isNull);
        expect(billing.cart, isEmpty);
        await sales.sales.reload();
        final SaleData sale = sales.sales.status.value.data.first;
        await sales.openSale(sale);
        return sales.sale.value!;
      }

      final SaleData first = await sell(3000);
      final returns = SaleReturnViewModel(first);
      await returns.loadLines();
      returns.setQuantity(returns.lines.value.data.single, 1000);
      final int refund = returns.refund;
      await returns.submit('Changed mind');
      await returns.loadLines();
      expect(returns.lines.value.data.single.leftMilli, 2000);
      expect(await sales.voidSale(first, 'Mistake'), isFalse);
      final SaleData second = await sell(1000);
      expect(await sales.voidSale(second, 'Mistake'), isTrue);
      expect(sales.sale.value!.isVoided, isTrue);
      await catalog.refreshReference();
      expect(product().stockMilli, 11000);

      await shifts.shifts.reload();
      expect(
        shifts.current!.expectedCash,
        expected + first.finalAmount - refund,
      );
      expect(
        await shifts.closeShift(
          shifts.current!,
          shifts.current!.expectedCash - 100,
          '',
        ),
        isTrue,
      );
      await shifts.shifts.reload();
      expect(shifts.shifts.status.value.data.first.variance, -100);

      final expenses = Get.put(ExpenseViewModel());
      await until(() => expenses.totalToday.value != null);
      final int before = expenses.totalToday.value!;
      await expenses.addExpense(
        category: 'Miscellaneous',
        amount: 700,
        method: PaymentMethod.cash,
        date: DateTime.now(),
        notes: tag,
      );
      await expenses.expenses.reload();
      expect(expenses.totalToday.value, before + 700);
      expect(
        await expenses.cancel(
          expenses.expenses.status.value.data.first,
          'Test entry',
        ),
        isTrue,
      );
      await expenses.expenses.reload();
      expect(expenses.totalToday.value, before);

      // Switched off, it can still be found and switched on again.
      final int id = product().id;
      await products.saveProduct(id, form(5500, isActive: false));
      products.search.value = tag;
      products.showInactive(true);
      await until(
        () =>
            products.products.status.value.data.length == 1 &&
            products.products.status.value.data.single.id == id,
      );
      expect(products.products.status.value.data.single.isActive, isFalse);
      await products.saveProduct(id, form(5500));

      final settings = Get.put(SettingViewModel());
      await until(() => settings.profile.value.data != null);
      final profile = settings.profile.value.data!;
      await settings.saveSettings({
        'name': profile.shop.name,
        'legal_name': profile.shop.legalName,
        'gstin': profile.shop.gstin,
        'phone': profile.shop.phone,
        'email': profile.shop.email,
        'address': profile.shop.address,
        'invoice_prefix': profile.settings.invoicePrefix,
        'discount_limit_cashier_pct': 7.5,
        'discount_limit_manager_pct': profile.settings.managerDiscountLimit,
        'round_off_enabled': profile.settings.roundOffEnabled,
        'allow_negative_stock': profile.settings.allowNegativeStock,
        'receipt_header': profile.settings.receiptHeader,
        'receipt_footer': profile.settings.receiptFooter,
        'thermal_printer_width': profile.settings.printerWidth,
      });
      await until(() => catalog.settings.cashierDiscountLimit == 7.5);

      final summary = Get.put(SummaryViewModel());
      final gst = Get.put(GstViewModel());
      final audit = Get.put(AuditViewModel());
      await until(
        () =>
            summary.summary.value.data.billCount > 0 &&
            gst.summary.value.data.totals.amount > 0 &&
            audit.logs.status.value.data.isNotEmpty,
      );
      expect(summary.summary.value.data.refunds, greaterThanOrEqualTo(refund));
      expect(audit.logs.status.value.data.first.event, 'settings.updated');
      expect((await audit.verify())!.isValid, isTrue);
      Get.reset();
    },
    timeout: const Timeout(Duration(minutes: 2)),
    skip:
        _url.isNotEmpty && _canWrite
            ? false
            : 'posts real entries; needs LIVE_URL and LIVE_WRITE=true',
  );
}
