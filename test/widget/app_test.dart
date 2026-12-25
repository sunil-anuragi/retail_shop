import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/screens/authentications/view/login_view.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/payment_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_item_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/cart_panel_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/widget/product_tile_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/receipt_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/sale_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/more/view/more_view.dart';
import 'package:retail_shop/screens/bottomBar/viewModel/bottom_bar_view_model.dart';
import 'package:retail_shop/screens/bottomBar/widget/bottom_nav_widget.dart';
import 'package:retail_shop/screens/drawer/report/view/report_view.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';
import 'package:retail_shop/screens/drawer/shop/view/shop_view.dart';
import 'package:retail_shop/screens/drawer/sync/view/sync_view.dart';

import 'package:retail_shop/util/user_details.dart';

import '../helper/test_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> openTab(WidgetTester tester, int tab) async {
    Get.find<BottomBarViewModel>().changeTab(tab);
    await settle(tester);
  }

  /// Scrolls the list in [area] until [text] is on screen.
  Future<void> reveal(WidgetTester tester, Finder text, Type area) async {
    await tester.scrollUntilVisible(
      text,
      150,
      scrollable:
          find
              .descendant(
                of: find.byType(area),
                matching: find.byType(Scrollable),
              )
              .first,
    );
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
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    // Items, customer and payment are all here.
    expect(find.byType(CartItemWidget), findsOneWidget);
    expect(find.text('Walk-in customer'), findsOneWidget);
    expect(find.text('Exact amount'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cash_received')), '500');
    await settle(tester);
    expect(find.text('₹225.00'), findsOneWidget);
    await tester.tap(find.text('Complete sale for ₹275'));
    await settle(tester);
    expect(find.byType(ReceiptWidget), findsOneWidget);
    expect(find.text('KR-A26-000013'), findsOneWidget);
    expect(api.sent('POST', 'sales'), hasLength(1));
    expect(find.text('Sale complete'), findsOneWidget);
    expect(find.text('Change to return'), findsOneWidget);
    expect(find.text('₹225.00'), findsOneWidget);
    await tester.tap(find.text('New bill'));
    await settle(tester);
    expect(find.byType(ProductTileWidget), findsWidgets);
    // What was sold is now one tap away, and nothing else is in that list.
    await tester.tap(find.text('Most sold'));
    await settle(tester);
    expect(find.byType(ProductTileWidget), findsOneWidget);
    // An older bill opened later is not shown as a new sale.
    await openTab(tester, BottomBarViewModel.sales);
    await tester.tap(find.byType(SaleWidget).first);
    await settle(tester);
    expect(find.text('Sale complete'), findsNothing);
    expect(find.text('Change to return'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('the raised button opens billing and counts items', (
    tester,
  ) async {
    await setUpApp();
    await pumpApp(tester);
    await tester.tap(find.byType(NewBillButton));
    await settle(tester);
    expect(find.byType(BottomNavWidget), findsNothing);
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await openTab(tester, BottomBarViewModel.home);
    expect(
      find.descendant(of: find.byType(NewBillButton), matching: find.text('1')),
      findsOneWidget,
    );
    // The part above the bar can be tapped too.
    await tester.tapAt(
      tester.getTopLeft(find.byType(BottomNavWidget)) +
          Offset(tester.getSize(find.byType(BottomNavWidget)).width / 2, -10),
    );
    await settle(tester);
    expect(find.byType(ProductTileWidget), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('change the quantity without opening the bill', (tester) async {
    await setUpApp();
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.billing);
    final BillingViewModel billing = Get.find();
    expect(find.text('Make bill'), findsNothing);
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await tester.tap(find.byTooltip('One more'));
    await settle(tester);
    expect(billing.cart.single.quantityMilli, 2000);
    await tester.tap(find.byTooltip('One less'));
    await settle(tester);
    expect(billing.cart.single.quantityMilli, 1000);
    // The back button closes the bill first and stays on the tab.
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    expect(find.byType(CartPanelWidget), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(CartPanelWidget), findsNothing);
    expect(find.byType(ProductTileWidget), findsWidgets);
    await tester.tap(find.byTooltip('Remove item'));
    await settle(tester);
    expect(billing.cart, isEmpty);
    await closeApp(tester);
  });

  testWidgets('a manager PIN allows a larger discount', (tester) async {
    await setUpApp(role: 'cashier');
    await pumpApp(tester, size: smallPhone);
    await openTab(tester, BottomBarViewModel.billing);
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    await tester.tap(find.text('Add discount'));
    await settle(tester);
    expect(find.byKey(const Key('approval_pin')), findsNothing);
    await tester.enterText(find.byKey(const Key('discount_field')), '10');
    await settle(tester);
    await tester.tap(find.text('Approve discount'));
    await settle(tester);
    expect(find.text('Enter the 4-digit PIN'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('approval_pin')), '2345');
    await tester.tap(find.text('Approve discount'));
    await settle(tester);
    expect(find.text('Approved by Meena'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('hidden tabs reload once when opened, not on every sale', (
    tester,
  ) async {
    final api = await setUpApp();
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.billing);
    // One load can read several pages.
    int loads() =>
        api
            .sent('GET', 'sales')
            .where((e) => e.queryParameters['page'] == 1)
            .length;
    final int before = loads();
    for (int i = 0; i < 3; i++) {
      Get.find<SyncController>().salesChanged.value++;
      await settle(tester);
    }
    expect(loads(), before);
    await openTab(tester, BottomBarViewModel.home);
    expect(loads(), before + 1);
    await closeApp(tester);
  });

  testWidgets('nothing can change while the sale is being posted', (
    tester,
  ) async {
    await setUpApp();
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.billing);
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    final BillingViewModel billing = Get.find();
    billing.isSaving.value = true;
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.byTooltip('One more'), warnIfMissed: false);
    await settle(tester);
    expect(billing.addProduct(billing.catalog.products.last), isFalse);
    expect(find.byType(PaymentWidget), findsOneWidget);
    expect(billing.cart.single.quantityMilli, 1000);
    billing.isSaving.value = false;
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(PaymentWidget), findsNothing);
    await closeApp(tester);
  });

  testWidgets('add from the product list, then make the bill', (tester) async {
    final api = await setUpApp();
    await pumpApp(tester);
    await openTab(tester, BottomBarViewModel.products);
    await tester.tap(find.byTooltip('Add to bill').first);
    await settle(tester);
    expect(find.text('1 item'), findsOneWidget);
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    // Selling on credit asks for the customer right here.
    await reveal(tester, find.text('Credit'), CartPanelWidget);
    await tester.tap(find.text('Credit'));
    await settle(tester);
    expect(find.text('Choose customer'), findsOneWidget);
    await tester.tap(find.textContaining('Complete sale'));
    await settle(tester);
    expect(find.text('Choose a customer to sell on credit'), findsOneWidget);
    await tester.tap(find.text('Cash'));
    await settle(tester);
    await tester.tap(find.textContaining('Complete sale'));
    await settle(tester);
    expect(api.sent('POST', 'sales'), hasLength(1));
    expect(find.text('Sale complete'), findsOneWidget);
    // Paid exactly, so there is nothing to give back.
    expect(find.text('Change to return'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('waiting bills are sent without a connection change', (
    tester,
  ) async {
    final api = await setUpApp();
    await pumpApp(tester);
    final SyncController sync = Get.find();
    await sync.addPending(
      PendingSale(
        clientTxnId: 'a',
        createdAt: DateTime(2026, 12, 25),
        shopId: 1,
        items: [],
        tenders: [],
        finalAmount: 100,
      ),
    );
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(api.sent('POST', 'sync/sales'), hasLength(1));
    expect(sync.pending, isEmpty);
    await closeApp(tester);
  });

  // Overflow and build errors fail these on their own.
  for (final (String name, Size size) in [
    ('phone', phone),
    ('small phone', smallPhone),
    ('phone on its side', phoneOnSide),
    ('desktop', desktop),
  ]) {
    testWidgets('every screen fits on a $name', (tester) async {
      await setUpApp();
      await pumpApp(tester, size: size);
      for (int tab = 0; tab < 5; tab++) {
        await openTab(tester, tab);
      }
      await openTab(tester, BottomBarViewModel.billing);
      await tester.tap(find.byType(ProductTileWidget).first);
      await settle(tester);
      if (size.width < 600) {
        await tester.tap(find.text('Make bill'));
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
      await reveal(tester, find.text('Split'), CartPanelWidget);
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
    await tester.tap(find.byType(ProductTileWidget).first);
    await settle(tester);
    await tester.tap(find.text('Make bill'));
    await settle(tester);
    await closeApp(tester);
  });

  testWidgets('the language changes at once, on login and in the menu', (
    tester,
  ) async {
    await setUpApp(loggedIn: false);
    await pumpApp(tester);
    await tester.tap(find.text('हिन्दी'));
    await settle(tester);
    expect(find.text('अपने काउंटर में लॉगिन करें'), findsOneWidget);
    // Messages below the fields are translated too.
    await tester.tap(find.text('लॉगिन करें'));
    await settle(tester);
    expect(find.text('सही ईमेल डालें'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret');
    await tester.tap(find.text('लॉगिन करें'));
    await settle(tester);
    expect(find.text('आज की बिक्री'), findsOneWidget);
    await openTab(tester, BottomBarViewModel.more);
    await reveal(tester, find.text('भाषा'), MoreView);
    await tester.tap(find.text('भाषा'));
    await settle(tester);
    await tester.tap(find.text('ગુજરાતી'));
    await settle(tester);
    expect(find.text('રોજનું કામ'), findsOneWidget);
    expect(await UserDetails().getLanguage, 'gu');
    await UserDetails().logoutUser();
    expect(await UserDetails().getLanguage, 'gu');
    await closeApp(tester);
  });

  for (final AppLanguage language in [
    AppLanguage.hindi,
    AppLanguage.gujarati,
  ]) {
    testWidgets('sell in ${language.name} on a small phone', (tester) async {
      final api = await setUpApp();
      await pumpApp(tester, size: smallPhone, language: language);
      for (int i = 0; i < 5; i++) {
        await openTab(tester, i);
      }
      await openTab(tester, BottomBarViewModel.billing);
      await tester.tap(find.byType(ProductTileWidget).first);
      await settle(tester);
      await tester.tap(find.text('Make bill'.tr));
      await settle(tester);
      await tester.tap(find.byType(FilledButton).last);
      await settle(tester);
      expect(find.byType(ReceiptWidget), findsOneWidget);
      expect(api.sent('POST', 'sales'), hasLength(1));
      await closeApp(tester);
    });
  }
}
