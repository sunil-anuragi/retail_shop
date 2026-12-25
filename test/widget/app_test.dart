import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_panel_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/receipt_widget.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';

import '../helper/test_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> openTab(WidgetTester tester, int tab) async {
    Get.find<BottomBarViewModel>().changeTab(tab);
    await settle(tester);
  }

  testWidgets('login shows field errors, then server errors, then opens', (
    tester,
  ) async {
    final api = await setUpApp(loggedIn: false);
    await pumpApp(tester);
    await tester.tap(find.text('Log in'));
    await settle(tester);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    final login = api.answers['POST auth/login']!;
    api.on('POST', 'auth/login', {
      'message': 'Invalid credentials.',
    }, status: 401);
    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret');
    await tester.tap(find.text('Log in'));
    await settle(tester);
    expect(find.text('Invalid credentials.'), findsOneWidget);

    api.answers['POST auth/login'] = login;
    await tester.tap(find.text('Log in'));
    await settle(tester);
    expect(find.text('Sales today'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a refused token goes back to login', (tester) async {
    final api = await setUpApp();
    await pumpApp(tester);
    api.on('GET', 'sales', {'message': 'Unauthenticated.'}, status: 401);
    await openTab(tester, BottomBarViewModel.billing);
    Get.toNamed(ReportView.reportView);
    await settle(tester);
    expect(find.byType(LoginView), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('sell one product for cash on a phone', (tester) async {
    final api = await setUpApp();
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.billing);
    await tester.enterText(find.byKey(const Key('billing_search')), 'butter');
    await settle(tester);
    await tester.tap(find.byType(ProductWidget).first);
    await settle(tester);
    expect(find.text('Bill (1)'), findsOneWidget);
    await tester.tap(find.text('Take payment'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('cash_received')), '500');
    await settle(tester);
    expect(find.text('₹225.00'), findsOneWidget);
    await tester.tap(find.text('Complete sale for ₹275'));
    await settle(tester);
    expect(find.byType(ReceiptWidget), findsOneWidget);
    expect(find.text('KR-A26-000013'), findsOneWidget);
    expect(api.sent('POST', 'sales'), hasLength(1));
    await closeApp(tester);
  });

  // Overflow and build errors fail these on their own.
  for (final (String name, Size size) in [
    ('phone', phone),
    ('small phone', smallPhone),
    ('desktop', desktop),
  ]) {
    testWidgets('every screen fits on a $name', (tester) async {
      await setUpApp();
      await pumpApp(tester, size: size);
      for (int tab = 0; tab < 5; tab++) {
        await openTab(tester, tab);
      }
      await openTab(tester, BottomBarViewModel.billing);
      await tester.tap(find.byType(ProductWidget).first);
      await settle(tester);
      if (size.width < 840) {
        await tester.tap(find.text('Bill (1)'));
        await settle(tester);
      }
      expect(find.byType(CartPanelWidget), findsOneWidget);
      for (final String route in [
        ReportView.reportView,
        SyncView.syncView,
        ShopView.shopView,
      ]) {
        Get.toNamed(route);
        await settle(tester);
        Get.back();
        await settle(tester);
      }
      await tester.tap(find.text('Take payment'));
      await settle(tester);
      await tester.tap(find.text('Split'));
      await settle(tester);
      await closeApp(tester);
    });
  }

  testWidgets('large text does not break billing', (tester) async {
    await setUpApp();
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.billing);
    await tester.tap(find.byType(ProductWidget).first);
    await settle(tester);
    await tester.tap(find.text('Take payment'));
    await settle(tester);
    await closeApp(tester);
  });
}
