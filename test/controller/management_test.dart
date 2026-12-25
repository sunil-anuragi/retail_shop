import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_return_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sale_return_view_model.dart';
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
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

void main() {
  late FakeApi api;

  setUp(() async {
    api = await setUpApp();
    await putControllers();
  });
  tearDown(Get.reset);

  Future<void> wait() => Future.delayed(const Duration(milliseconds: 50));
  Map<String, dynamic> body(String method, String path) =>
      Map<String, dynamic>.from(api.sent(method, path).last.data as Map);

  Future<bool> addExpense(ExpenseViewModel vm, int amount) => vm
      .addExpense(
        category: 'Tea',
        amount: amount,
        method: PaymentMethod.bankTransfer,
        date: DateTime(2026, 12, 25),
        notes: '',
      )
      .then((_) => true);

  test('an entry without an answer is sent again under the same key', () async {
    final ExpenseViewModel vm = Get.put(ExpenseViewModel());
    String key(int i) =>
        '${api.sent('POST', 'expenses')[i].headers['Idempotency-Key']}';
    final answer = api.answers['POST expenses']!;
    api.offline('POST', 'expenses');
    await addExpense(vm, 5000);
    await addExpense(vm, 5000);
    expect(key(1), key(0));
    await addExpense(vm, 6000);
    expect(key(2), isNot(key(0)), reason: 'changed, so it is another entry');

    api.answers['POST expenses'] = answer;
    await addExpense(vm, 6000);
    expect(key(3), key(2));
    await addExpense(vm, 6000);
    expect(key(4), isNot(key(3)), reason: 'the one before was saved');
    expect(vm.isSaving.value, isFalse);
    expect(body('POST', 'expenses'), {
      'category': 'Tea',
      'amount': 6000,
      'payment_method': 'bank_transfer',
      'expense_date': '2026-12-25',
    });
  });

  test('expense totals come with the list', () async {
    final ExpenseViewModel vm = Get.put(ExpenseViewModel());
    await wait();
    expect(vm.totalToday.value, greaterThan(0));
    final cancelled = vm.expenses.status.value.data.firstWhere(
      (e) => e.isCancelled,
    );
    expect(cancelled.cancelReason, 'Entered twice');
  });

  test('shift: only my own open one is offered for closing', () async {
    final ShiftViewModel vm = Get.put(ShiftViewModel());
    await wait();
    final shifts = vm.shifts.status.value.data;
    expect(shifts.where((e) => e.isOpen), isNotEmpty);
    expect(vm.current, isNull, reason: 'the open one is of the manager');
    expect(shifts.first.variance, -60000);
    expect(ShiftViewModel.difference(-60000), '₹600.00 short');
    expect(await vm.openShift(50000), isTrue);
    expect(body('POST', 'shifts'), {
      'opening_cash': 50000,
      'counter_code': 'A',
    });
    expect(await vm.closeShift(shifts.first, 50000, ''), isTrue);
  });

  test('return: earlier returns are taken off and refund is rounded', () async {
    final SaleData sale = SaleData.fromJson(
      fixture('sale_voided')
        ..['id'] = 3
        ..['status'] = 'completed'
        ..['items'][0]['id'] = 6
        ..['items'][0]['quantity'] = '3.000'
        ..['items'][0]['total_amount'] = 10000,
    );
    api.on('GET', 'sales/3/returns', fixture('sale_returns'));
    final SaleReturnViewModel vm = Get.put(SaleReturnViewModel(sale));
    await wait();
    final ReturnLine line = vm.lines.value.data.single;
    expect(line.leftMilli, 2000);
    await vm.submit('Damaged');
    expect(api.sent('POST', 'sales/3/returns'), isEmpty);

    vm.setQuantity(line, 2000);
    vm.setDamaged(line, true);
    expect(vm.refund, 6666, reason: '33.33 each, as the server rounds');
    await vm.submit('Damaged');
    expect(body('POST', 'sales/3/returns'), {
      'refund_method': 'cash',
      'reason': 'Damaged',
      'items': [
        {'sale_item_id': 6, 'quantity': 2.0, 'disposition': 'damaged'},
      ],
    });
  });

  test('ledger: a payment changes the balance', () async {
    final LedgerViewModel vm = Get.put(
      LedgerViewModel(const LedgerParty(ApiUrl.customers, 2, 'Rajesh')),
    );
    await wait();
    expect(vm.balance.value, 1302500);
    expect(vm.entries.status.value.data.first.label, 'Payment');
    expect(vm.entries.status.value.data.first.amount, -5000);
    expect(await vm.pay(5000, PaymentMethod.upi, 'U1'), isTrue);
    expect(body('POST', 'customers/2/payments'), {
      'amount': 5000,
      'method': 'upi',
      'reference_note': 'U1',
    });
  });

  test('purchase: total equals the server, and too much paid stops', () async {
    final PurchaseViewModel vm = Get.put(PurchaseViewModel());
    final ProductData p = Get.find<CatalogController>().products.first;
    final PurchaseData saved = PurchaseData.fromJson(
      fixture('purchase_created'),
    );
    vm.supplier.value = SupplierData(id: 2, name: 'Amul');
    PurchaseLine line(int milli) => PurchaseLine(
      product: p,
      quantityMilli: milli,
      unitCost: 24000,
      taxRate: 12,
    );
    vm.setLine(line(1000));
    vm.setLine(line(2500));
    expect(vm.lines, hasLength(1));
    expect(vm.total, saved.totalAmount);

    Future<void> submit(int paid) => vm.submit(
      invoiceNumber: 'INV-77',
      invoiceDate: DateTime(2026, 12, 25),
      paidAmount: paid,
      method: PaymentMethod.cash,
    );
    await submit(vm.total + 1);
    expect(api.sent('POST', 'purchases'), isEmpty);
    await submit(10000);
    expect(body('POST', 'purchases')['items'], [
      {'product_id': p.id, 'quantity': 2.5, 'unit_cost': 24000, 'tax_rate': 12},
    ]);
    expect(saved.dueAmount, saved.totalAmount - 10000);
  });

  test('stock taken away is sent as a negative change', () async {
    Get.put(BottomBarViewModel());
    final ProductViewModel vm = Get.put(ProductViewModel());
    final ProductData p = vm.catalog.products.first;
    expect(p.purchaseCost, 24000);
    expect(vm.catalog.units, isNotEmpty);
    expect(vm.catalog.taxCategories, isNotEmpty);
    expect(await vm.adjustStock(p, -2000, 'Broken'), isTrue);
    expect(body('POST', 'stock/adjustments')['quantity'], -2);
    await vm.saveProduct(p.id, {'name': 'New'});
    expect(api.sent('PUT', 'products/1'), hasLength(1));
  });

  test('reports, GST, settings and audit are read', () async {
    final summary = Get.put(SummaryViewModel());
    final gst = Get.put(GstViewModel());
    final setting = Get.put(SettingViewModel());
    final audit = Get.put(AuditViewModel());
    await wait();
    expect(summary.summary.value.data.netSales, 226300);
    expect(summary.summary.value.data.topProducts.first.$2, 5000);
    final data = gst.summary.value.data;
    expect(data.rates.first.name, '12%');
    expect(data.totals.tax, 19153);
    expect(
      data.b2cAmount + data.b2b.fold(0, (sum, e) => sum + e.amount),
      data.totals.amount,
    );
    expect(setting.profile.value.data!.settings.roundOffEnabled, isTrue);
    expect(audit.logs.status.value.data, isNotEmpty);
    expect((await audit.verify())!.isValid, isTrue);
  });
}
