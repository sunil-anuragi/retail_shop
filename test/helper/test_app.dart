import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/main.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/user_details.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

const Size phone = Size(375, 812);
const Size smallPhone = Size(320, 640);
const Size phoneOnSide = Size(812, 375);
const Size desktop = Size(1280, 800);

/// The list shows this month, whenever the tests run.
Map<String, dynamic> _expensesOfToday() {
  final Map<String, dynamic> json = fixture('expenses');
  for (final e in json['data'] as List) {
    e['expense_date'] = DateTime.now().toIso8601String();
  }
  return json;
}

/// Fresh storage and a server that knows every endpoint.
Future<FakeApi> setUpApp({bool loggedIn = true, String role = 'owner'}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (_) async => ['wifi'],
      );
  final Map<String, dynamic> login = fixture('login');
  (login['user'] as Map)['role'] = role;
  final Map<String, dynamic> me = fixture('me');
  (me['user'] as Map)['role'] = role;
  if (loggedIn) {
    await UserDetails().saveUserDetails(AuthenticationModel.fromJson(login));
  }
  return FakeApi()
    ..on('GET', 'health', {'status': 'ok'})
    ..on('POST', 'auth/login', login)
    ..on('GET', 'auth/me', me)
    ..on('POST', 'auth/logout', {'message': 'ok'})
    ..on('GET', 'products', fixture('products'))
    ..on('GET', 'products/lookup', fixture('lookup'))
    ..on('GET', 'customers', fixture('customers'))
    ..on('POST', 'customers', fixture('customer_created'), status: 201)
    ..on('GET', 'sales', fixture('sales'))
    ..on('POST', 'sales', fixture('sale_created'), status: 201)
    ..on('POST', 'approvals/discount', {
      'approval_token': 'tok',
      'expires_at': '2026-12-25T10:15:00+00:00',
      'approver': 'Meena',
    }, status: 201)
    ..on('GET', 'sales/3', fixture('sale_show'))
    ..on('GET', 'sync/reference', fixture('reference'))
    ..on('POST', 'sync/sales', fixture('sync_upload'))
    ..on('GET', 'sync/status', fixture('sync_status'))
    ..on('GET', 'shifts', fixture('shifts'))
    ..on('POST', 'shifts', fixture('shift_opened'), status: 201)
    ..on('POST', 'shifts/2/close', fixture('shift_closed'))
    ..on('GET', 'sales/3/returns', fixture('sale_returns_none'))
    ..on('POST', 'sales/3/returns', fixture('sale_return_created'), status: 201)
    ..on('POST', 'sales/3/void', fixture('sale_voided'))
    ..on('GET', 'expenses', _expensesOfToday())
    ..on('POST', 'expenses', fixture('expense_created'), status: 201)
    ..on('GET', 'suppliers', fixture('suppliers'))
    ..on('POST', 'suppliers', fixture('supplier_created'), status: 201)
    ..on('GET', 'suppliers/2/ledger', fixture('supplier_ledger'))
    ..on(
      'POST',
      'suppliers/2/payments',
      fixture('supplier_payment'),
      status: 201,
    )
    ..on('GET', 'customers/2/ledger', fixture('customer_ledger'))
    ..on(
      'POST',
      'customers/2/payments',
      fixture('customer_payment'),
      status: 201,
    )
    ..on('GET', 'purchases', fixture('purchases'))
    ..on('GET', 'purchases/3', fixture('purchase_created'))
    ..on('POST', 'purchases', fixture('purchase_created'), status: 201)
    ..on('GET', 'stock/movements', fixture('stock_movements'))
    ..on('POST', 'stock/adjustments', fixture('stock_adjusted'), status: 201)
    ..on('POST', 'products', fixture('product_created'), status: 201)
    ..on('PUT', 'products/1', fixture('product_created'))
    ..on('GET', 'reports/summary', fixture('report_summary'))
    ..on('GET', 'gst/summary', fixture('gst_summary'))
    ..on('GET', 'gst/export', fixture('gst_export'))
    ..on('GET', 'settings', fixture('settings'))
    ..on('PUT', 'settings', fixture('settings'))
    ..on('GET', 'audit', fixture('audit'))
    ..on('GET', 'audit/verify', fixture('audit_verify'));
}

/// The controllers that live as long as the app, with the catalogue loaded.
Future<void> putControllers() async {
  Get.testMode = true;
  await Get.put(AuthenticationViewModel()).loadSavedUser();
  await Get.put(CatalogController()).load();
  await Get.put(SyncController()).ready;
}

Future<void> loadFonts() async {
  for (final (String family, String path, List<String> weights) in [
    (
      'Inter',
      'assets/fonts/Inter/Inter',
      ['Regular', 'Medium', 'SemiBold', 'Bold'],
    ),
    (
      'PlusJakartaSans',
      'assets/fonts/Plus_Jakarta_Sans/PlusJakartaSans',
      ['Bold', 'ExtraBold'],
    ),
    for (final String script in ['Devanagari', 'Gujarati'])
      (
        'NotoSans$script',
        'assets/fonts/Noto_Sans_$script/NotoSans$script',
        ['Regular', 'SemiBold', 'Bold'],
      ),
  ]) {
    final FontLoader loader = FontLoader(family);
    for (final String w in weights) {
      loader.addFont(rootBundle.load('$path-$w.ttf'));
    }
    await loader.load();
  }
}

/// Starts the app at [size] and waits until the first screen has settled.
Future<void> pumpApp(
  WidgetTester tester, {
  Size size = phone,
  AppLanguage language = AppLanguage.english,
}) async {
  Get.locale = language.locale;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
  await settle(tester);
}

/// pumpAndSettle never ends while a shimmer or progress circle is on screen.
Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Lets toasts and timers run out, then drops every controller.
Future<void> closeApp(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  Get.reset();
  Get.locale = null;
}
