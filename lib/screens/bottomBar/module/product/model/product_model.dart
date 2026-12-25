import 'package:retail_shop/util/json_parse.dart';

class ProductModel {
  int currentPage;
  int lastPage;
  int total;
  List<ProductData> data;

  ProductModel({
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.data = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    currentPage: parseInt(json['current_page']) ?? 1,
    lastPage: parseInt(json['last_page']) ?? 1,
    total: parseInt(json['total']) ?? 0,
    data: parseList(json['data'], ProductData.fromJson),
  );
}

class ProductData {
  int id;
  int? categoryId;
  int? unitId;
  int? taxCategoryId;
  String name;
  String sku;
  String? hsnSac;

  /// Paise.
  int sellingPrice;

  /// Paise. Null for a cashier: the server does not send it.
  int? purchaseCost;
  bool isActive;
  int reorderLevelMilli;
  double taxRate;
  String? taxName;
  String unitCode;
  bool allowFractional;
  int stockMilli;
  List<String> barcodes;

  ProductData({
    required this.id,
    required this.name,
    this.categoryId,
    this.unitId,
    this.taxCategoryId,
    this.purchaseCost,
    this.isActive = true,
    this.sku = '',
    this.hsnSac,
    this.sellingPrice = 0,
    this.reorderLevelMilli = 0,
    this.taxRate = 0,
    this.taxName,
    this.unitCode = 'pcs',
    this.allowFractional = false,
    this.stockMilli = 0,
    this.barcodes = const [],
  });

  /// Built once: billing filters the whole catalogue on every key press.
  late final String searchText =
      '$name $sku ${barcodes.join(' ')}'.toLowerCase();

  /// Same test as `Product::isLowStock()` on the server.
  bool get isLowStock => stockMilli <= reorderLevelMilli;
  bool get isOutOfStock => stockMilli <= 0;

  factory ProductData.fromJson(Map<String, dynamic> json) {
    final dynamic tax = json['tax_category'];
    final dynamic unit = json['unit'];
    final dynamic stock = json['stock_balance'];
    return ProductData(
      id: parseInt(json['id'])!,
      categoryId: parseInt(json['category_id']),
      unitId: parseInt(json['unit_id']),
      taxCategoryId: parseInt(json['tax_category_id']),
      purchaseCost: parseInt(json['purchase_cost']),
      isActive: json['is_active'] != false,
      name: '${json['name'] ?? ''}',
      sku: '${json['sku'] ?? ''}',
      hsnSac: json['hsn_sac'],
      sellingPrice: parseInt(json['selling_price']) ?? 0,
      reorderLevelMilli: parseMilli(json['reorder_level']),
      taxRate: tax is Map ? parseDouble(tax['rate']) ?? 0 : 0,
      taxName: tax is Map ? tax['name'] : null,
      unitCode: unit is Map ? '${unit['code'] ?? 'pcs'}' : 'pcs',
      allowFractional: unit is Map && unit['allow_fractional'] == true,
      stockMilli: stock is Map ? parseMilli(stock['quantity']) : 0,
      barcodes: parseList(json['barcodes'], (e) => '${e['barcode']}'),
    );
  }
}

class CategoryData {
  int id;
  String name;

  CategoryData({required this.id, required this.name});

  factory CategoryData.fromJson(Map<String, dynamic> json) =>
      CategoryData(id: parseInt(json['id'])!, name: '${json['name'] ?? ''}');
}

class UnitData {
  int id;
  String name;
  String code;

  UnitData({required this.id, required this.name, required this.code});

  factory UnitData.fromJson(Map<String, dynamic> json) => UnitData(
    id: parseInt(json['id'])!,
    name: '${json['name'] ?? ''}',
    code: '${json['code'] ?? ''}',
  );
}

class TaxCategoryData {
  int id;
  String name;

  TaxCategoryData({required this.id, required this.name});

  factory TaxCategoryData.fromJson(Map<String, dynamic> json) =>
      TaxCategoryData(id: parseInt(json['id'])!, name: '${json['name'] ?? ''}');
}
