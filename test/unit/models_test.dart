import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/api/api_service.dart';
import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/enum/user_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/reference_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/drawer/report/model/day_summary_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';

import '../helper/fake_api.dart';

void main() {
  test('login survives being saved and read back', () {
    final a = AuthenticationModel.fromJson(fixture('login'));
    final b = AuthenticationModel.fromJson(a.toJson());
    expect(b.accessToken, 'test-token');
    expect(b.user?.userType, UserType.owner);
    expect(b.shop?.stateCode, '24');
  });

  test('settings sent as the text "false" are read as false', () {
    final r = ReferenceModel.fromJson(fixture('reference'));
    expect(r.settings.allowNegativeStock, isFalse);
    expect(r.settings.roundOffEnabled, isTrue);
    expect(r.settings.cashierDiscountLimit, 5);
    expect(r.products, isNotEmpty);
    expect(r.customers, isNotEmpty);
  });

  test('product reads price, tax, stock and barcode', () {
    final p = ProductData.fromJson(fixture('products')['data'][0]);
    expect(p.sellingPrice, 27500);
    expect(p.taxRate, 12);
    expect(p.stockMilli, 45000);
    expect(p.barcodes, ['8901262010053']);
  });

  test('sale reads its items and tenders', () {
    final s = SaleData.fromJson(fixture('sale_created')['sale']);
    expect(s.invoiceNumber, 'KR-A26-000013');
    expect(s.finalAmount, 27500);
    expect(s.items.single.quantityMilli, 1000);
    expect(s.tenders.single.method, TenderType.cash);
  });

  group('waiting bill', () {
    final PendingSale sale = PendingSale(
      clientTxnId: 'txn-1',
      createdAt: DateTime(2026, 12, 25, 10),
      shopId: 1,
      counterCode: 'B',
      customerId: 4,
      discountPercent: 5,
      items: [
        CartItem(
          productId: 1,
          name: 'Rice',
          unitPrice: 5000,
          taxRate: 5,
          quantityMilli: 1250,
        ),
      ],
      tenders: [SaleTenderData(method: TenderType.upi, amount: 5900)],
      finalAmount: 5900,
    );

    test('sends the fields the API accepts', () {
      final body = sale.toApi();
      expect(body['client_txn_id'], 'txn-1');
      expect(body['counter_code'], 'B');
      expect(body['customer_id'], 4);
      expect(body['discount_percentage'], 5);
      expect(body['items'], [
        {
          'product_id': 1,
          'quantity': 1.25,
          'unit_price': 5000,
          'tax_rate': 5.0,
        },
      ]);
      expect(body['tenders'][0]['method'], 'upi');
    });

    test('survives being saved and read back', () {
      expect(PendingSale.fromJson(sale.toJson()).toApi(), sale.toApi());
    });
  });

  test('day summary leaves out void bills', () {
    final one = SaleData.fromJson(fixture('sale_created')['sale']);
    final gone = SaleData.fromJson({
      ...fixture('sale_created')['sale'],
      'status': 'voided',
    });
    final s = DaySummary.fromSales([one, one, gone]);
    expect(s.billCount, 2);
    expect(s.total, 55000);
    expect(s.averageBill, 27500);
    expect(s.tenders[TenderType.cash], 55000);
    expect(s.gstSlabs.single.rate, 12);
    expect(s.gstSlabs.single.tax, 2 * 2946);
    expect(s.topItems.single.quantityMilli, 2000);
  });

  group('error text', () {
    String text(int status, Object? body) => ApiService.errorFrom(
      Response(
        requestOptions: RequestOptions(),
        statusCode: status,
        data: body,
      ),
    );
    test('joins validation messages', () {
      expect(
        text(422, {
          'message': 'x',
          'errors': {
            'phone': ['Phone is taken'],
            'name': ['Name is required'],
          },
        }),
        'Phone is taken\nName is required',
      );
    });
    test('never shows server internals', () {
      expect(text(500, {'message': 'SQLSTATE[42]'}), isNot(contains('SQL')));
      expect(text(502, '<html>'), startsWith('The server had a problem'));
    });
  });

  test('a barcode wins over the SKU of another product', () {
    final r = ReferenceModel(
      products: [
        ProductData(id: 1, name: 'A', sku: 'X1'),
        ProductData(id: 2, name: 'B', sku: 'B2', barcodes: ['x1']),
      ],
    );
    expect(r.productsByCode['x1']?.id, 2);
    expect(r.productsByCode['b2']?.id, 2);
    expect(r.productsById[1]?.name, 'A');
  });

  test('settings are read the way the server reads them', () {
    const s = ShopSettings({
      'discount_limit_cashier_pct': '7.5',
      'round_off_enabled': 'false',
      'allow_negative_stock': '1',
    });
    expect(s.cashierDiscountLimit, 7.5);
    expect(s.roundOffEnabled, isFalse);
    expect(s.allowNegativeStock, isTrue);
    expect(const ShopSettings({}).roundOffEnabled, isTrue);
  });

  test('an offline bill shows the time it was made', () {
    final sale = SaleData.fromJson({
      'client_created_at': '2026-12-24T10:00:00.000000Z',
      'created_at': '2026-12-25T09:00:00.000000Z',
    });
    expect(sale.createdAt?.toUtc(), DateTime.utc(2026, 12, 24, 10));
  });
}
