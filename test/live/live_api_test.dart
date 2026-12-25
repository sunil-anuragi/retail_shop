import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';
import 'package:retail_shop/util/tax_engine.dart';
import 'package:uuid/uuid.dart';

/// Runs against a real backend, and is skipped unless one is named:
///
///   flutter test test/live --dart-define=LIVE_URL=http://localhost:8003
///     --dart-define=LIVE_EMAIL=... --dart-define=LIVE_PASSWORD=...
///
/// Only reads, unless --dart-define=LIVE_WRITE=true. That posts two real bills,
/// which the API cannot undo, so use it on a test database only.
const String _url = String.fromEnvironment('LIVE_URL');
const String _email = String.fromEnvironment('LIVE_EMAIL');
const String _password = String.fromEnvironment('LIVE_PASSWORD');
const bool _canWrite = bool.fromEnvironment('LIVE_WRITE');

void main() {
  Future<Map<String, dynamic>> get(String url, [Map<String, dynamic>? query]) {
    late Map<String, dynamic> body;
    return apiService
        .getRequest(
          url: url,
          query: query,
          onSuccess: (d) => body = d['response'],
          onError: (msg) => fail('GET $url: $msg'),
        )
        .then((_) => body);
  }

  Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> params, [
    Map<String, dynamic>? header,
  ]) {
    late Map<String, dynamic> body;
    return apiService
        .postRequest(
          url: url,
          params: params,
          header: header,
          onSuccess: (d) => body = d['response'],
          onError: (msg) => fail('POST $url: $msg'),
        )
        .then((_) => body);
  }

  group('live API', () {
    late ReferenceModel reference;

    setUpAll(() async {
      ApiUrl.setBaseUrl(_url);
      final auth = Get.put(AuthenticationViewModel());
      auth.authModel.value = AuthenticationModel.fromJson(
        await post(ApiUrl.login, {
          'email': _email,
          'password': _password,
          'device_name': 'live-test',
        }),
      );
      expect(auth.isLoggedIn, isTrue);
      reference = ReferenceModel.fromJson(await get(ApiUrl.syncReference));
    });

    tearDownAll(() async {
      await post(ApiUrl.logout, {});
      Get.reset();
    });

    test('health and current user', () async {
      expect((await get(ApiUrl.health))['status'], 'ok');
      final me = AuthenticationModel.fromJson(await get(ApiUrl.me));
      expect(me.user?.email, _email);
      expect(me.shop?.id, isNotNull);
    });

    test('products, lookup, customers and sales are readable', () async {
      expect(reference.products, isNotEmpty);
      final products = ProductModel.fromJson(await get(ApiUrl.products));
      expect(products.data, isNotEmpty);
      final ProductData p = reference.products.first;
      final found = await get(ApiUrl.productLookup, {'barcode': p.sku});
      expect(ProductData.fromJson(found['product']).sku, p.sku);
      CustomerModel.fromJson(await get(ApiUrl.customers));
      final sales = SaleModel.fromJson(await get(ApiUrl.sales));
      if (sales.data.isNotEmpty) {
        final int id = sales.data.first.id!;
        expect(SaleData.fromJson(await get(ApiUrl.saleDetail(id))).id, id);
      }
    });

    test(
      'a bill gets the total this app works out, and only one invoice',
      () async {
        final ProductData p = reference.products.firstWhere(
          (e) => e.stockMilli >= 1000 && e.sellingPrice > 0,
        );
        final CartItem item = CartItem.fromProduct(p);
        final int total =
            TaxEngine.calculate(
              items: [item.taxLine],
              gstScheme: reference.settings.gstScheme,
              priceMode: reference.settings.priceMode,
              roundOffEnabled: reference.settings.roundOffEnabled,
            ).finalAmount;
        final PendingSale sale = PendingSale(
          clientTxnId: const Uuid().v4(),
          createdAt: DateTime.now(),
          items: [item],
          tenders: [SaleTenderData(method: TenderType.cash, amount: total)],
          finalAmount: total,
        );
        final header = {'Idempotency-Key': sale.clientTxnId};
        final first = await post(ApiUrl.sales, sale.toApi(), header);
        final again = await post(ApiUrl.sales, sale.toApi(), header);
        expect(SaleData.fromJson(first['sale']).finalAmount, total);
        expect(again['sale']['id'], first['sale']['id']);
      },
      skip: _canWrite ? false : 'posts a real bill; needs LIVE_WRITE=true',
    );

    test(
      'an offline bill keeps its discount and the time it was made',
      () async {
        final ProductData p = reference.products.firstWhere(
          (e) => e.stockMilli >= 1000 && e.sellingPrice > 0,
        );
        final CartItem item = CartItem.fromProduct(p);
        final int total =
            TaxEngine.calculate(
              items: [item.taxLine],
              billDiscount: TaxEngine.percentOf(p.sellingPrice, 4),
              gstScheme: reference.settings.gstScheme,
              priceMode: reference.settings.priceMode,
              roundOffEnabled: reference.settings.roundOffEnabled,
            ).finalAmount;
        final PendingSale sale = PendingSale(
          clientTxnId: const Uuid().v4(),
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          counterCode: 'B',
          items: [item],
          discountPercent: 4,
          tenders: [SaleTenderData(method: TenderType.cash, amount: total)],
          finalAmount: total,
        );
        final body = {
          'device_identifier': 'POS-COUNTER-B',
          'sales': [sale.toApi()],
        };
        final first = (await post(ApiUrl.syncSales, body))['results'][0];
        expect(first['status'], 'created', reason: '${first['error']}');
        final again = (await post(ApiUrl.syncSales, body))['results'][0];
        expect(again['status'], 'duplicate');

        final sales = SaleModel.fromJson(await get(ApiUrl.sales));
        final saved = sales.data.firstWhere(
          (e) => e.invoiceNumber == first['invoice_number'],
        );
        expect(saved.finalAmount, total);
        expect(
          saved.createdAt!.difference(sale.createdAt).inSeconds.abs(),
          lessThan(2),
        );
      },
      skip: _canWrite ? false : 'posts a real bill; needs LIVE_WRITE=true',
    );
  }, skip: _url.isEmpty ? 'needs LIVE_URL' : false);
}
