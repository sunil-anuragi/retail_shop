import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/user_details.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

void main() {
  late FakeApi api;
  late BillingViewModel billing;
  late ProductData butter;

  Future<void> start({String role = 'owner'}) async {
    api = await setUpApp(role: role);
    await putControllers();
    billing = Get.put(BillingViewModel());
    butter = billing.catalog.productById(1)!;
  }

  setUp(start);
  tearDown(Get.reset);

  String sentTxn(int i) => api.sent('POST', 'sales')[i].data['client_txn_id'];

  testWidgets('adding twice raises the quantity', (_) async {
    billing.addProduct(butter);
    billing.addProduct(butter);
    expect(billing.cart.single.quantityMilli, 2000);
    expect(billing.totals.finalAmount, 55000);
  });

  testWidgets('stops at the stock when the shop does not allow less', (
    tester,
  ) async {
    billing.addProduct(butter);
    expect(billing.setQuantity(billing.cart.single, butter.stockMilli), isTrue);
    expect(billing.addProduct(butter), isFalse);
    expect(billing.cart.single.quantityMilli, butter.stockMilli);
  });

  testWidgets('pieces cannot be sold in fractions', (_) async {
    billing.addProduct(butter);
    expect(billing.setQuantity(billing.cart.single, 1500), isFalse);
  });

  testWidgets('scanned code adds the product', (_) async {
    await billing.addByCode('8901262010053');
    expect(billing.cart.single.productId, 1);
    expect(api.sent('GET', 'products/lookup'), isEmpty);
  });

  testWidgets('discount stops at the limit of the role', (_) async {
    Get.reset();
    await start(role: 'cashier');
    expect(billing.setDiscount(5, ''), isNull);
    expect(billing.setDiscount(5.01, ''), contains('5%'));
    expect(billing.discountPercent.value, 5);
  });

  testWidgets('hold and recall bring back the same bill', (_) async {
    billing.addProduct(butter);
    billing.setDiscount(10, 'Regular');
    await billing.holdBill();
    expect(billing.cart, isEmpty);
    expect(await UserDetails().getHeldBills, hasLength(1));
    await billing.recallBill(billing.heldBills.single);
    expect(billing.cart.single.productId, 1);
    expect(billing.discountPercent.value, 10);
    expect(await UserDetails().getHeldBills, isEmpty);
  });

  group('payment', () {
    testWidgets('posts the bill total, not the cash handed over', (_) async {
      billing.addProduct(butter);
      billing.startPayment();
      billing.setCashReceived(50000);
      await billing.completeSale();
      final sent = api.sent('POST', 'sales').single;
      expect(sent.data['tenders'][0]['amount'], 27500);
      expect(sent.headers['Idempotency-Key'], sent.data['client_txn_id']);
      expect(sent.headers['X-Shop-Id'], '1');
      expect(sent.headers['Authorization'], 'Bearer test-token');
      expect(billing.cart, isEmpty);
      expect(butter.stockMilli, 44000);
    });

    testWidgets('refuses too little cash', (_) async {
      billing.addProduct(butter);
      billing.startPayment();
      billing.setCashReceived(27400);
      await billing.completeSale();
      expect(billing.paymentError.value, isNotNull);
      expect(api.sent('POST', 'sales'), isEmpty);
    });

    testWidgets('split parts must add up to the total', (_) async {
      billing.addProduct(butter);
      billing.startPayment();
      billing.isSplit.value = true;
      billing.split[TenderType.cash] = 10000;
      billing.split[TenderType.upi] = 10000;
      await billing.completeSale();
      expect(billing.paymentError.value, contains('₹75.00'));
      billing.split[TenderType.upi] = 17500;
      await billing.completeSale();
      expect(api.sent('POST', 'sales').single.data['tenders'], hasLength(2));
    });

    testWidgets('credit needs a customer with a limit', (_) async {
      billing.addProduct(butter);
      billing.startPayment();
      billing.method.value = TenderType.credit;
      await billing.completeSale();
      expect(billing.paymentError.value, contains('Choose a customer'));
      billing.customer.value = billing.catalog.customers.firstWhere(
        (e) => e.id == 1,
      );
      await billing.completeSale();
      expect(billing.paymentError.value, contains('no credit limit'));
      expect(api.sent('POST', 'sales'), isEmpty);
    });

    testWidgets('trying again reuses the id, a changed bill does not', (
      _,
    ) async {
      api.on('POST', 'sales', {'message': 'Down'}, status: 503);
      billing.addProduct(butter);
      await Future<void>.value();
      billing.startPayment();
      await billing.completeSale();
      await billing.completeSale();
      expect(sentTxn(1), sentTxn(0));
      billing.addProduct(butter);
      await Future<void>.value();
      billing.startPayment();
      await billing.completeSale();
      expect(sentTxn(2), isNot(sentTxn(0)));
      expect(billing.cart, isNotEmpty);
    });

    testWidgets('without a connection the bill is saved and sent later', (
      _,
    ) async {
      final SyncController sync = Get.find();
      api.offline('POST', 'sales');
      billing.addProduct(butter);
      billing.startPayment();
      await billing.completeSale();
      expect(billing.cart, isEmpty);
      expect(sync.waitingCount, 1);
      expect(await UserDetails().getPendingSales, hasLength(1));

      expect(await sync.flush(), 1);
      final body = api.sent('POST', 'sync/sales').single.data;
      expect(body['sales'][0]['client_txn_id'], sentTxn(0));
      expect(sync.pending, isEmpty);
      expect(await UserDetails().getPendingSales, isEmpty);
    });

    testWidgets('credit is not taken without a connection', (_) async {
      api.offline('POST', 'sales');
      billing.addProduct(butter);
      billing.customer.value = billing.catalog.customers.firstWhere(
        (e) => e.id == 4,
      );
      billing.startPayment();
      billing.method.value = TenderType.credit;
      await billing.completeSale();
      expect(billing.paymentError.value, contains('need a connection'));
      expect(Get.find<SyncController>().pending, isEmpty);
      expect(billing.cart, isNotEmpty);
    });
  });

  testWidgets('catalogue is there after a restart without a connection', (
    _,
  ) async {
    api.offline('GET', 'sync/reference');
    Get.delete<CatalogController>(force: true);
    final CatalogController catalog = Get.put(CatalogController());
    await catalog.load();
    expect(catalog.hasData, isTrue);
    expect(catalog.productById(1)?.name, 'Amul Butter 500g');
  });
}
