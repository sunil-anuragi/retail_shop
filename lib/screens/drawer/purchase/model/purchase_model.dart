import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/json_parse.dart';

/// Supplier bill. All amounts are in paise.
class PurchaseData {
  int id;
  String supplierName;
  String invoiceNumber;
  DateTime? invoiceDate;
  int subtotal;
  int taxAmount;
  int totalAmount;
  int paidAmount;
  PaymentMethod method;
  List<PurchaseItemData> items;

  PurchaseData({
    required this.id,
    this.supplierName = '',
    this.invoiceNumber = '',
    this.invoiceDate,
    this.subtotal = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.method = PaymentMethod.cash,
    this.items = const [],
  });

  int get dueAmount => totalAmount - paidAmount;

  factory PurchaseData.fromJson(Map<String, dynamic> json) => PurchaseData(
    id: parseInt(json['id'])!,
    supplierName:
        json['supplier'] is Map ? '${json['supplier']['name'] ?? ''}' : '',
    invoiceNumber: '${json['invoice_number'] ?? ''}',
    invoiceDate: parseDay(json['invoice_date']),
    subtotal: parseInt(json['subtotal']) ?? 0,
    taxAmount: parseInt(json['tax_amount']) ?? 0,
    totalAmount: parseInt(json['total_amount']) ?? 0,
    paidAmount: parseInt(json['paid_amount']) ?? 0,
    method: PaymentMethod.fromString(json['payment_method']),
    items: parseList(json['items'], PurchaseItemData.fromJson),
  );
}

class PurchaseItemData {
  String productName;
  int quantityMilli;
  int unitCost;
  double taxRate;
  int totalAmount;

  PurchaseItemData({
    required this.productName,
    this.quantityMilli = 0,
    this.unitCost = 0,
    this.taxRate = 0,
    this.totalAmount = 0,
  });

  factory PurchaseItemData.fromJson(Map<String, dynamic> json) =>
      PurchaseItemData(
        productName:
            json['product'] is Map ? '${json['product']['name'] ?? ''}' : '',
        quantityMilli: parseMilli(json['quantity']),
        unitCost: parseInt(json['unit_cost']) ?? 0,
        taxRate: parseDouble(json['tax_rate']) ?? 0,
        totalAmount: parseInt(json['total_amount']) ?? 0,
      );
}

/// A line while the purchase is being entered. The cost is before GST.
class PurchaseLine {
  final ProductData product;
  final int quantityMilli;
  final int unitCost;
  final double taxRate;

  const PurchaseLine({
    required this.product,
    required this.quantityMilli,
    required this.unitCost,
    required this.taxRate,
  });

  // Rounded the same way as `PurchasePostingService`.
  int get subtotal => (quantityMilli * unitCost / 1000).round();
  int get tax => (subtotal * taxRate / 100).round();
  int get total => subtotal + tax;

  Map<String, dynamic> toJson() => {
    'product_id': product.id,
    'quantity': quantityMilli / 1000,
    'unit_cost': unitCost,
    'tax_rate': taxRate,
  };
}
