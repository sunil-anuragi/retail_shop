import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/main.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/user_details.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

const Size phone = Size(375, 812);
const Size smallPhone = Size(320, 640);
const Size desktop = Size(1280, 800);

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
    ..on('GET', 'sales/3', fixture('sale_show'))
    ..on('GET', 'sync/reference', fixture('reference'))
    ..on('POST', 'sync/sales', fixture('sync_upload'))
    ..on('GET', 'sync/status', fixture('sync_status'));
}

/// The controllers that live as long as the app, with the catalogue loaded.
Future<void> putControllers() async {
  Get.testMode = true;
  await Get.put(AuthenticationViewModel()).loadSavedUser();
  await Get.put(CatalogController()).load();
  await Get.put(SyncController()).ready;
}

Future<void> loadFonts() async {
  final FontLoader loader = FontLoader('PlusJakartaSans');
  for (final String w in [
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
  ]) {
    loader.addFont(
      rootBundle.load('assets/fonts/Plus_Jakarta_Sans/PlusJakartaSans-$w.ttf'),
    );
  }
  await loader.load();
}

/// Starts the app at [size] and waits until the first screen has settled.
Future<void> pumpApp(WidgetTester tester, {Size size = phone}) async {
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
}
