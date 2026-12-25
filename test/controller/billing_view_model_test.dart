import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/tax_engine.dart';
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

  test('adding twice raises the quantity', () async {
    billing.addProduct(butter);
    billing.addProduct(butter);
    expect(billing.cart.single.quantityMilli, 2000);
    expect(billing.totals.finalAmount, 55000);
  });

  test('stops at the stock when the shop does not allow less', () async {
    billing.addProduct(butter);
    expect(billing.setQuantity(billing.cart.single, butter.stockMilli), isTrue);
    expect(billing.addProduct(butter), isFalse);
    expect(billing.cart.single.quantityMilli, butter.stockMilli);
  });

  test('pieces cannot be sold in fractions', () async {
    billing.addProduct(butter);
    expect(billing.setQuantity(billing.cart.single, 1500), isFalse);
  });

  test('a bill refused for an old price gets the new one', () async {
    billing.addProduct(butter);
    billing.addProduct(butter);
    billing.cashReceived.value = 100000;
    api.on('POST', 'sales', {
      'message': 'The price has changed.',
      'errors': {
        'price': ['The price has changed for: Amul Butter 500g.'],
      },
    }, status: 422);
    final Map<String, dynamic> reference = fixture('reference');
    reference['products'][0]['selling_price'] = 28000;
    api.on('GET', 'sync/reference', reference);
    await billing.completeSale();
    expect(billing.cart.single.unitPrice, 28000);
    expect(billing.cart.single.quantityMilli, 2000);
    expect(billing.paymentError.value, contains('Prices have changed'));
    await billing.completeSale();
    expect(sentTxn(1), isNot(sentTxn(0)));
  });

  test('scanned code adds the product', () async {
    await billing.addByCode('8901262010053');
    expect(billing.cart.single.productId, 1);
    expect(api.sent('GET', 'products/lookup'), isEmpty);
  });

  test('discount stops at the limit of the role', () async {
    Get.reset();
    await start(role: 'cashier');
    expect(billing.setDiscount(5, ''), isNull);
    expect(billing.setDiscount(5.01, ''), contains('5%'));
    expect(billing.discountPercent.value, 5);
  });

  group('a discount above the limit', () {
    setUp(() async {
      Get.reset();
      await start(role: 'cashier');
      billing.addProduct(butter);
    });

    test('is posted with the approval of a manager, once', () async {
      expect(await billing.approveDiscount(10, 'Regular', '2345'), isNull);
      expect(billing.needsApproval, isFalse);
      await billing.completeSale();
      final Map sent = api.sent('POST', 'sales').single.data;
      expect(sent['approval_token'], 'tok');
      expect(sent['discount_percentage'], 10);
      expect(billing.approval.value, isNull);
    });

    test('changes nothing when the PIN is wrong', () async {
      api.on('POST', 'approvals/discount', {
        'message': 'Wrong PIN',
      }, status: 422);
      expect(await billing.approveDiscount(10, '', '0000'), 'Wrong PIN');
      expect(billing.discountPercent.value, 0);
    });

    test('is not saved for later without a connection', () async {
      await billing.approveDiscount(10, '', '2345');
      api.offline('POST', 'sales');
      await billing.completeSale();
      expect(billing.paymentError.value, contains('needs a connection'));
      expect(billing.sync.pending, isEmpty);
      expect(billing.cart, isNotEmpty);
    });

    test('must be approved again after the bill was on hold', () async {
      await billing.approveDiscount(10, '', '2345');
      await billing.holdBill();
      await billing.recallBill(billing.heldBills.single);
      expect(billing.needsApproval, isTrue);
      await billing.completeSale();
      expect(billing.paymentError.value, contains('manager PIN'));
      expect(api.sent('POST', 'sales'), isEmpty);
    });
  });

  test('hold and recall bring back the same bill', () async {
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
    test('posts the bill total, not the cash handed over', () async {
      billing.addProduct(butter);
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

    test('refuses too little cash', () async {
      billing.addProduct(butter);
      billing.setCashReceived(27400);
      await billing.completeSale();
      expect(billing.paymentError.value, isNotNull);
      expect(api.sent('POST', 'sales'), isEmpty);
    });

    test('split parts must add up to the total', () async {
      billing.addProduct(butter);
      billing.isSplit.value = true;
      billing.split[TenderType.cash] = 10000;
      billing.split[TenderType.upi] = 10000;
      await billing.completeSale();
      expect(billing.paymentError.value, contains('₹75.00'));
      billing.split[TenderType.upi] = 17500;
      await billing.completeSale();
      expect(api.sent('POST', 'sales').single.data['tenders'], hasLength(2));
    });

    test('credit needs a customer with a limit', () async {
      billing.addProduct(butter);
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

    test('trying again reuses the id, a changed bill does not', () async {
      api.on('POST', 'sales', {'message': 'Down'}, status: 503);
      billing.addProduct(butter);
      await Future<void>.value();
      await billing.completeSale();
      await billing.completeSale();
      expect(sentTxn(1), sentTxn(0));
      billing.addProduct(butter);
      await Future<void>.value();
      await billing.completeSale();
      expect(sentTxn(2), isNot(sentTxn(0)));
      expect(billing.cart, isNotEmpty);
    });

    test('without a connection the bill is saved and sent later', () async {
      final SyncController sync = Get.find();
      api.offline('POST', 'sales');
      billing.addProduct(butter);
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

    test('credit is not taken without a connection', () async {
      api.offline('POST', 'sales');
      billing.addProduct(butter);
      billing.customer.value = billing.catalog.customers.firstWhere(
        (e) => e.id == 4,
      );
      billing.method.value = TenderType.credit;
      await billing.completeSale();
      expect(billing.paymentError.value, contains('need a connection'));
      expect(Get.find<SyncController>().pending, isEmpty);
      expect(billing.cart, isNotEmpty);
    });
  });

  test('catalogue is there after a restart without a connection', () async {
    api.offline('GET', 'sync/reference');
    Get.delete<CatalogController>(force: true);
    final CatalogController catalog = Get.put(CatalogController());
    await catalog.load();
    expect(catalog.hasData, isTrue);
    expect(catalog.productById(1)?.name, 'Amul Butter 500g');
  });

  test('a bill held while saved ones still load is kept', () async {
    billing.addProduct(butter);
    await billing.holdBill();
    Get.delete<BillingViewModel>();
    final BillingViewModel reopened = Get.put(BillingViewModel());
    reopened.addProduct(butter);
    await reopened.holdBill();
    expect(reopened.heldBills, hasLength(2));
    expect(await UserDetails().getHeldBills, hasLength(2));
  });

  test('a discount at the limit never rounds above it', () async {
    Get.reset();
    await start(role: 'cashier');
    for (int price = 27501; price < 27600; price++) {
      billing.cart.assignAll([
        CartItem(productId: 1, name: 'A', unitPrice: price, taxRate: 12),
      ]);
      expect(billing.setDiscount(5, ''), isNull);
      await billing.completeSale();
      final Map sent = api.sent('POST', 'sales').last.data;
      // The steps of SalePostingService::postSale.
      final int discount = (price * sent['discount_percentage'] / 100).round();
      expect(discount / price * 100, lessThanOrEqualTo(5), reason: '$price');
      expect(discount, inInclusiveRange(price * 5 ~/ 100, price * 5 / 100 + 1));
      expect(
        sent['tenders'][0]['amount'],
        TaxEngine.calculate(
          items: [TaxLine(quantityMilli: 1000, unitPrice: price, taxRate: 12)],
          billDiscount: discount,
        ).finalAmount,
      );
    }
  });
}
