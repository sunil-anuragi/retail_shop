import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/json_parse.dart';

/// `GET sync/reference`: all a counter needs to bill without a connection.
class ReferenceModel {
  DateTime? syncedAt;
  ShopData? shop;
  ShopSettings settings;
  List<CategoryData> categories;
  List<ProductData> products;
  List<CustomerData> customers;

  ReferenceModel({
    this.syncedAt,
    this.shop,
    this.settings = const ShopSettings({}),
    this.categories = const [],
    this.products = const [],
    this.customers = const [],
  });

  factory ReferenceModel.fromJson(Map<String, dynamic> json) => ReferenceModel(
    syncedAt: parseDate(json['synced_at']),
    shop: json['shop'] == null ? null : ShopData.fromJson(json['shop']),
    // PHP encodes an empty settings map as a list.
    settings: ShopSettings(
      json['settings'] is Map
          ? Map<String, dynamic>.from(json['settings'])
          : {},
    ),
    categories: parseList(json['categories'], CategoryData.fromJson),
    products: parseList(json['products'], ProductData.fromJson),
    customers: parseList(json['customers'], CustomerData.fromJson),
  );
}

/// Shop settings are plain strings; the fallbacks match `SalePostingService`.
class ShopSettings {
  final Map<String, dynamic> values;

  const ShopSettings(this.values);

  String _get(String key, String fallback) => '${values[key] ?? fallback}';

  String get gstScheme => _get('gst_scheme', 'regular');
  String get priceMode => _get('price_mode', 'inclusive');
  String get invoicePrefix => _get('invoice_prefix', 'KR');
  double get cashierDiscountLimit =>
      double.tryParse(_get('discount_limit_cashier_pct', '5')) ?? 5;
  double get managerDiscountLimit =>
      double.tryParse(_get('discount_limit_manager_pct', '20')) ?? 20;

  /// The server casts this string with PHP `(bool)`, so even "false" is on.
  /// Totals must equal the server's, so the app reads it the same way.
  bool get roundOffEnabled =>
      !['', '0'].contains(_get('round_off_enabled', 'true'));

  bool get allowNegativeStock =>
      ['true', '1'].contains(_get('allow_negative_stock', 'false'));

  String get receiptHeader => _get('receipt_header', '');
  String get receiptFooter => _get('receipt_footer', '');
  String get printerWidth => _get('thermal_printer_width', '80mm');
}
