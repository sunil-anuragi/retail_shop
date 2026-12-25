import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';

import '../helper/fake_api.dart';
import '../helper/test_app.dart';

PendingSale bill(String id, {double discount = 0, int shopId = 1}) =>
    PendingSale(
      clientTxnId: id,
      createdAt: DateTime(2026, 12, 25),
      shopId: shopId,
      discountPercent: discount,
      items: [
        CartItem(productId: 1, name: 'Butter', unitPrice: 27500, taxRate: 12),
      ],
      tenders: [SaleTenderData(method: TenderType.cash, amount: 27500)],
      finalAmount: 27500,
    );

void main() {
  late FakeApi api;
  late SyncController sync;

  setUp(() async {
    api = await setUpApp();
    await putControllers();
    sync = Get.find();
  });
  tearDown(Get.reset);

  testWidgets('a refused bill keeps its reason and lets the rest through', (
    _,
  ) async {
    api.answers['POST sync/sales'] =
        (r) =>
            r.data['sales'][0]['client_txn_id'] == 'bad'
                ? (500, {'message': 'SQLSTATE'})
                : (200, fixture('sync_upload'));
    api.on('POST', 'sales', {'message': 'Insufficient stock'}, status: 422);
    await sync.addPending(bill('bad'));
    await sync.addPending(bill('good'));

    expect(await sync.flush(), 1);
    expect(sync.pending.single.clientTxnId, 'bad');
    expect(sync.pending.single.error, 'Insufficient stock');

    // Not tried again until someone asks for it.
    final int before = api.requests.length;
    expect(await sync.flush(), 0);
    expect(api.requests.length, before);
  });

  testWidgets('a discounted bill skips sync/sales, which drops discounts', (
    _,
  ) async {
    await sync.addPending(bill('d', discount: 5));
    expect(await sync.flush(), 1);
    expect(api.sent('POST', 'sync/sales'), isEmpty);
    expect(api.sent('POST', 'sales').single.data['discount_percentage'], 5);
  });

  testWidgets('stops at the first bill when the connection is gone', (_) async {
    api.offline('POST', 'sync/sales');
    await sync.addPending(bill('a'));
    await sync.addPending(bill('b'));
    expect(await sync.flush(), 0);
    expect(api.sent('POST', 'sync/sales'), hasLength(1));
    expect(sync.waitingCount, 2);
    expect(sync.isSyncing.value, isFalse);
  });

  testWidgets('a bill of another shop is never sent to this one', (_) async {
    await sync.addPending(bill('x', shopId: 99));
    expect(await sync.flush(), 0);
    expect(api.sent('POST', 'sync/sales'), isEmpty);
  });
}
