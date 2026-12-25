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
  List<UnitData> units;
  List<TaxCategoryData> taxCategories;
  final List<ProductData> products;
  List<CustomerData> customers;

  ReferenceModel({
    this.syncedAt,
    this.shop,
    this.settings = const ShopSettings({}),
    this.categories = const [],
    this.units = const [],
    this.taxCategories = const [],
    this.products = const [],
    this.customers = const [],
  });

  late final Map<int, ProductData> productsById = {
    for (final ProductData p in products) p.id: p,
  };

  /// Lower-case barcode or SKU. A barcode wins over another product's SKU, the
  /// same order as `products/lookup`.
  late final Map<String, ProductData> productsByCode = _indexCodes();

  Map<String, ProductData> _indexCodes() {
    final Map<String, ProductData> index = {};
    for (final ProductData p in products) {
      for (final String b in p.barcodes) {
        index.putIfAbsent(b.toLowerCase(), () => p);
      }
    }
    for (final ProductData p in products) {
      index.putIfAbsent(p.sku.toLowerCase(), () => p);
    }
    return index;
  }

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
    units: parseList(json['units'], UnitData.fromJson),
    taxCategories: parseList(json['tax_categories'], TaxCategoryData.fromJson),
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

  /// Totals must equal the server's, so this reads text as `getBoolSetting` does.
  bool _flag(String key, bool fallback) => [
    'true',
    '1',
    'on',
    'yes',
  ].contains(_get(key, '$fallback').trim().toLowerCase());

  bool get roundOffEnabled => _flag('round_off_enabled', true);
  bool get allowNegativeStock => _flag('allow_negative_stock', false);

  String get receiptHeader => _get('receipt_header', '');
  String get receiptFooter => _get('receipt_footer', '');
  String get printerWidth => _get('thermal_printer_width', '80mm');
}
