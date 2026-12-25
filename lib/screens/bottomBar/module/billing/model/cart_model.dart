import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/tax_engine.dart';

class CartItem {
  final int productId;
  final String name;
  final String unitCode;
  final String? hsnSac;
  final int unitPrice;
  final double taxRate;
  final bool allowFractional;
  int quantityMilli;

  CartItem({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.taxRate,
    this.unitCode = 'pcs',
    this.hsnSac,
    this.allowFractional = false,
    this.quantityMilli = 1000,
  });

  factory CartItem.fromProduct(ProductData p) => CartItem(
    productId: p.id,
    name: p.name,
    unitPrice: p.sellingPrice,
    taxRate: p.taxRate,
    unitCode: p.unitCode,
    hsnSac: p.hsnSac,
    allowFractional: p.allowFractional,
  );

  TaxLine get taxLine => TaxLine(
    quantityMilli: quantityMilli,
    unitPrice: unitPrice,
    taxRate: taxRate,
  );

  int get amount => TaxEngine.lineAmount(quantityMilli, unitPrice);

  /// Fields `POST sales` and `POST sync/sales` accept for an item.
  Map<String, dynamic> toApi() => {
    'product_id': productId,
    'quantity': quantityMilli / 1000,
    'unit_price': unitPrice,
    'tax_rate': taxRate,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: parseInt(json['product_id'])!,
    name: '${json['name']}',
    unitPrice: parseInt(json['unit_price']) ?? 0,
    taxRate: parseDouble(json['tax_rate']) ?? 0,
    unitCode: '${json['unit_code'] ?? 'pcs'}',
    hsnSac: json['hsn_sac'],
    allowFractional: json['allow_fractional'] == true,
    quantityMilli: parseInt(json['quantity_milli']) ?? 1000,
  );

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'name': name,
    'unit_price': unitPrice,
    'tax_rate': taxRate,
    'unit_code': unitCode,
    'hsn_sac': hsnSac,
    'allow_fractional': allowFractional,
    'quantity_milli': quantityMilli,
  };
}

/// A bill set aside so the next customer can be served.
class HeldBill {
  final DateTime heldAt;
  final CustomerData? customer;
  final List<CartItem> items;
  final double discountPercent;
  final String discountReason;
  final int total;

  HeldBill({
    required this.heldAt,
    required this.items,
    this.customer,
    this.discountPercent = 0,
    this.discountReason = '',
    this.total = 0,
  });

  factory HeldBill.fromJson(Map<String, dynamic> json) => HeldBill(
    heldAt: parseDate(json['held_at']) ?? DateTime.now(),
    customer:
        json['customer'] == null
            ? null
            : CustomerData.fromJson(json['customer']),
    items: parseList(json['items'], CartItem.fromJson),
    discountPercent: parseDouble(json['discount_percent']) ?? 0,
    discountReason: '${json['discount_reason'] ?? ''}',
    total: parseInt(json['total']) ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'held_at': heldAt.toIso8601String(),
    'customer': customer?.toJson(),
    'items': items.map((e) => e.toJson()).toList(),
    'discount_percent': discountPercent,
    'discount_reason': discountReason,
    'total': total,
  };
}
