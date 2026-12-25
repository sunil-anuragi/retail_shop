import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/view/customer_view.dart';
import 'package:retail_shop/screens/bottomBar/module/more/view/more_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/view/product_form_view.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_card_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_detail_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_return_view.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/audit/view/audit_view.dart';
import 'package:retail_shop/screens/drawer/expense/view/add_expense_view.dart';
import 'package:retail_shop/screens/drawer/expense/view/expense_view.dart';
import 'package:retail_shop/screens/drawer/gst/view/gst_view.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/screens/drawer/ledger/view/ledger_view.dart';
import 'package:retail_shop/screens/drawer/purchase/view/add_purchase_view.dart';
import 'package:retail_shop/screens/drawer/purchase/view/purchase_view.dart';
import 'package:retail_shop/screens/drawer/setting/view/setting_view.dart';
import 'package:retail_shop/screens/drawer/shift/view/shift_view.dart';
import 'package:retail_shop/screens/drawer/stock/view/stock_movement_view.dart';
import 'package:retail_shop/screens/drawer/summary/view/summary_view.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_form_view.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_view.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(WidgetTester tester, String route, [Object? args]) async {
    Get.toNamed(route, arguments: args);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  /// Sale 3 as the sales list has it.
  SaleData sale() => SaleData.fromJson(
    fixture('sale_voided')
      ..['id'] = 3
      ..['status'] = 'completed',
  );

  // Overflow and build errors fail these on their own.
  for (final (String name, Size size, double text, AppLanguage language) in [
    ('phone', phone, 1.0, AppLanguage.english),
    ('small phone', smallPhone, 1.0, AppLanguage.english),
    ('phone with large text', phone, 1.3, AppLanguage.english),
    ('phone on its side', phoneOnSide, 1.0, AppLanguage.english),
    ('desktop', desktop, 1.0, AppLanguage.english),
    ('small phone, Hindi', smallPhone, 1.0, AppLanguage.hindi),
    ('small phone, Gujarati', smallPhone, 1.0, AppLanguage.gujarati),
  ]) {
    testWidgets('management screens fit on a $name', (tester) async {
      await setUpApp();
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, size: size, language: language);
      final product = Get.find<CatalogController>().products.first;
      // A form opens on top of its list, which holds its controller.
      for (final List<(String, Object?)> stack in [
        [(ShiftView.shiftView, null)],
        [(CustomerView.customerView, null)],
        [
          (ExpenseView.expenseView, null),
          (AddExpenseView.addExpenseView, null),
        ],
        [
          (SupplierView.supplierView, null),
          (SupplierFormView.supplierFormView, null),
        ],
        [
          (PurchaseView.purchaseView, null),
          (AddPurchaseView.addPurchaseView, null),
        ],
        [
          (
            LedgerView.ledgerView,
            const LedgerParty(ApiUrl.customers, 2, 'Rajesh Patel'),
          ),
        ],
        [(StockMovementView.stockMovementView, null)],
        [(ProductFormView.productFormView, product)],
        [(SaleReturnView.saleReturnView, sale())],
        [(SummaryView.summaryView, null)],
        [(GstView.gstView, null)],
        [(SettingView.settingView, null)],
        [(AuditView.auditView, null)],
      ]) {
        for (final (String route, Object? args) in stack) {
          await open(tester, route, args);
          expect(find.text('Could not load'), findsNothing, reason: route);
          for (final e in find.byType(Scrollable).evaluate().take(1)) {
            await tester.drag(find.byWidget(e.widget), const Offset(0, -2000));
            await settle(tester);
          }
        }
        for (int i = 0; i < stack.length; i++) {
          Get.back();
          await settle(tester);
        }
      }
      await closeApp(tester);
    });
  }

  testWidgets('a tap on the graph shows that day', (tester) async {
    final api = await setUpApp();
    await pumpApp(tester);
    final Map<String, dynamic> good = fixture('report_summary')
      ..['gross_profit'] = 100000;
    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    api.answers['GET reports/summary'] =
        (r) => (
          200,
          r.queryParameters['to'] == today ? fixture('report_summary') : good,
        );
    await open(tester, SummaryView.summaryView, null);
    Finder detail(String text) => find.descendant(
      of: find.byKey(const Key('profit_detail')),
      matching: find.text(text),
    );
    expect(find.text('Loss after expenses'), findsOneWidget);
    expect(detail('Loss ₹833.03'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profit_bar_0')));
    await settle(tester);
    expect(detail('Profit ₹79.50'), findsOneWidget);
    // Another range starts at its last bar again.
    await tester.tap(find.text('Last 7 days'));
    await settle(tester);
    expect(detail('Loss ₹833.03'), findsOneWidget);
    await closeApp(tester);
  });

  for (final (String role, Set<String> shown, Set<String> hidden) in [
    ('cashier', {'Shifts', 'Day report'}, {'Purchases', 'Audit log'}),
    ('manager', {'Shifts', 'Purchases', 'Shop settings'}, {'Audit log'}),
    ('owner', {'Purchases', 'Audit log'}, <String>{}),
  ]) {
    testWidgets('the menu of a $role', (tester) async {
      await setUpApp(role: role);
      await pumpApp(tester, size: const Size(420, 1200));
      Get.find<BottomBarViewModel>().changeTab(BottomBarViewModel.more);
      await settle(tester);
      Finder inMenu(String tile) =>
          find.descendant(of: find.byType(MoreView), matching: find.text(tile));
      for (final String tile in shown) {
        expect(inMenu(tile), findsOneWidget, reason: tile);
      }
      for (final String tile in hidden) {
        expect(inMenu(tile), findsNothing, reason: tile);
      }
      await closeApp(tester);
    });
  }

  testWidgets('a cashier cannot return or void', (tester) async {
    await setUpApp(role: 'cashier');
    await pumpApp(tester);
    await open(tester, SaleDetailView.saleDetailView, sale());
    expect(find.byTooltip('Return or void'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('return one item of a bill', (tester) async {
    final api = await setUpApp(role: 'manager');
    api.on(
      'GET',
      'sales/3',
      fixture('sale_voided')
        ..['id'] = 3
        ..['status'] = 'completed',
    );
    await pumpApp(tester);
    await open(tester, SaleDetailView.saleDetailView, sale());
    await tap(tester, find.byTooltip('Return or void'));
    await tap(tester, find.text('Return items'));
    final int? item = sale().items.first.id;
    await tester.enterText(find.byKey(Key('return_$item')), '1');
    await settle(tester);
    await tap(tester, find.text('Refund ₹275.00'));
    expect(find.text('Enter a reason of at least 3 letters'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Damaged pack');
    await tap(tester, find.text('Refund ₹275.00'));
    expect(api.sent('POST', 'sales/3/returns'), hasLength(1));
    expect(find.byType(SaleReturnView), findsNothing);
    await closeApp(tester);
  });

  testWidgets('void asks for a reason and marks the bill', (tester) async {
    final api = await setUpApp(role: 'manager');
    api.on(
      'GET',
      'sales/3',
      fixture('sale_voided')
        ..['id'] = 3
        ..['status'] = 'completed',
    );
    api.on('POST', 'sales/3/void', fixture('sale_voided')..['id'] = 3);
    await pumpApp(tester);
    await open(tester, SaleDetailView.saleDetailView, sale());
    await tap(tester, find.byTooltip('Return or void'));
    await tap(tester, find.text('Void bill'));
    await tester.enterText(find.byType(TextFormField), 'Wrong item');
    await tap(tester, find.text('Void bill').last);
    expect(find.text('This bill is void'), findsOneWidget);
    expect(find.byTooltip('Return or void'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('enter a purchase from supplier to save', (tester) async {
    final api = await setUpApp(role: 'manager');
    await pumpApp(tester);
    await open(tester, PurchaseView.purchaseView);
    await tap(tester, find.byTooltip('Add purchase'));
    // Twice: the supplier list must still be there after the sheet closed.
    for (int i = 0; i < 2; i++) {
      await tap(
        tester,
        find.textContaining(i == 0 ? 'Choose supplier' : 'Amul Fresh'),
      );
      await tap(tester, find.text('Amul Fresh Dairy Depot').last);
    }
    await tester.enterText(find.byKey(const Key('purchase_invoice')), 'B-1');
    await tap(tester, find.text('Add item'));
    await tap(tester, find.byType(ProductWidget).first);
    await tester.enterText(find.byKey(const Key('purchase_quantity')), '10');
    await tap(tester, find.text('Add to purchase'));
    // Leaving would lose the items.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    await tap(tester, find.textContaining('Save purchase of'));
    expect(api.sent('POST', 'purchases'), hasLength(1));
    expect(find.byType(AddPurchaseView), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a saved form closes while a message is on screen', (
    tester,
  ) async {
    final api = await setUpApp();
    final answer = api.answers['POST suppliers']!;
    api.on('POST', 'suppliers', {'message': 'Name is taken'}, status: 422);
    await pumpApp(tester);
    await open(tester, SupplierView.supplierView);
    await tap(tester, find.byTooltip('Add supplier'));
    await tester.enterText(find.byKey(const Key('supplier_name')), 'Zed');
    await tester.tap(find.widgetWithText(FilledButton, 'Add supplier'));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Name is taken'), findsOneWidget);
    api.answers['POST suppliers'] = answer;
    await tester.tap(find.widgetWithText(FilledButton, 'Add supplier'));
    await settle(tester);
    expect(find.byType(SupplierFormView), findsNothing);
    await closeApp(tester);
  });

  testWidgets('fix the stock of a product', (tester) async {
    final api = await setUpApp(role: 'manager');
    await pumpApp(tester);
    Get.find<BottomBarViewModel>().changeTab(BottomBarViewModel.products);
    await settle(tester);
    await tap(tester, find.byType(ProductCardWidget).first);
    await tap(tester, find.text('Fix stock'));
    await tester.enterText(find.byKey(const Key('adjust_quantity')), '2');
    await tester.enterText(find.byType(TextFormField).last, 'Broken');
    await tap(tester, find.text('Save stock'));
    expect(api.sent('POST', 'stock/adjustments').single.data['quantity'], -2);
    await closeApp(tester);
  });
}
