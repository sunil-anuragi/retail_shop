import 'package:retail_shop/enum/tender_type.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/customer/model/customer_model.dart';
import 'package:retail_shop/util/json_parse.dart';

class SaleModel {
  int currentPage;
  int lastPage;
  int total;
  List<SaleData> data;

  SaleModel({
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.data = const [],
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) => SaleModel(
    currentPage: parseInt(json['current_page']) ?? 1,
    lastPage: parseInt(json['last_page']) ?? 1,
    total: parseInt(json['total']) ?? 0,
    data: parseList(json['data'], SaleData.fromJson),
  );
}

/// All amounts are in paise.
class SaleData {
  int? id;

  /// Null while the bill is waiting to be sent.
  String? invoiceNumber;
  int subtotal;
  int discountAmount;
  double discountPercentage;
  String? discountReason;
  int taxableAmount;
  int cgstAmount;
  int sgstAmount;
  int igstAmount;
  int roundOff;
  int finalAmount;
  String? status;
  DateTime? createdAt;

  /// Day the bill counts for in the reports.
  DateTime? businessDate;
  List<SaleItemData> items;
  List<SaleTenderData> tenders;
  CustomerData? customer;
  String? cashierName;
  ShopData? shop;

  SaleData({
    this.id,
    this.invoiceNumber,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.discountPercentage = 0,
    this.discountReason,
    this.taxableAmount = 0,
    this.cgstAmount = 0,
    this.sgstAmount = 0,
    this.igstAmount = 0,
    this.roundOff = 0,
    this.finalAmount = 0,
    this.status,
    this.createdAt,
    this.businessDate,
    this.items = const [],
    this.tenders = const [],
    this.customer,
    this.cashierName,
    this.shop,
  });

  bool get isVoided => status == 'voided';
  bool get isPendingSync => invoiceNumber == null;
  int get totalTax => cgstAmount + sgstAmount + igstAmount;

  /// Before returns and shop expenses. Null for a void bill, and for cashiers,
  /// who are not told what goods cost.
  int? get profit {
    if (isVoided || items.isEmpty) return null;
    int cost = 0;
    for (final SaleItemData item in items) {
      final int? unitCost = item.unitCost;
      if (unitCost == null) return null;
      cost += (unitCost * item.quantityMilli / 1000).round();
    }
    return taxableAmount - cost;
  }

  String get customerName => customer?.name ?? 'Walk-in customer';

  factory SaleData.fromJson(Map<String, dynamic> json) => SaleData(
    id: parseInt(json['id']),
    invoiceNumber: json['invoice_number'],
    subtotal: parseInt(json['subtotal']) ?? 0,
    discountAmount: parseInt(json['discount_amount']) ?? 0,
    discountPercentage: parseDouble(json['discount_percentage']) ?? 0,
    discountReason: json['discount_reason'],
    taxableAmount: parseInt(json['taxable_amount']) ?? 0,
    cgstAmount: parseInt(json['cgst_amount']) ?? 0,
    sgstAmount: parseInt(json['sgst_amount']) ?? 0,
    igstAmount: parseInt(json['igst_amount']) ?? 0,
    roundOff: parseInt(json['round_off']) ?? 0,
    finalAmount: parseInt(json['final_amount']) ?? 0,
    status: json['status'],
    // Offline bills reach the server later than they were made.
    createdAt:
        parseDate(json['client_created_at'] ?? json['created_at'])?.toLocal(),
    businessDate: parseDay(json['business_date']),
    items: parseList(json['items'], SaleItemData.fromJson),
    tenders: parseList(json['tenders'], SaleTenderData.fromJson),
    customer:
        json['customer'] == null
            ? null
            : CustomerData.fromJson(json['customer']),
    cashierName: json['user'] is Map ? json['user']['name'] : null,
    shop: json['shop'] == null ? null : ShopData.fromJson(json['shop']),
  );
}

class SaleItemData {
  int? id;
  int? productId;
  String productName;
  String? hsnSac;
  String unitCode;
  int quantityMilli;
  int unitPrice;
  int discountAmount;
  int taxableAmount;
  double taxRate;
  int taxAmount;
  int totalAmount;

  /// Purchase price of one unit when it was sold.
  int? unitCost;

  SaleItemData({
    this.id,
    this.productId,
    required this.productName,
    this.hsnSac,
    this.unitCode = 'pcs',
    required this.quantityMilli,
    required this.unitPrice,
    this.discountAmount = 0,
    this.taxableAmount = 0,
    this.taxRate = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.unitCost,
  });

  factory SaleItemData.fromJson(Map<String, dynamic> json) => SaleItemData(
    id: parseInt(json['id']),
    productId: parseInt(json['product_id']),
    productName: '${json['product_name'] ?? ''}',
    hsnSac: json['hsn_sac'],
    unitCode: '${json['unit_code'] ?? 'pcs'}',
    quantityMilli: ((parseDouble(json['quantity']) ?? 0) * 1000).round(),
    unitPrice: parseInt(json['unit_price']) ?? 0,
    discountAmount: parseInt(json['discount_amount']) ?? 0,
    taxableAmount: parseInt(json['taxable_amount']) ?? 0,
    taxRate: parseDouble(json['tax_rate']) ?? 0,
    taxAmount:
        (parseInt(json['cgst_amount']) ?? 0) +
        (parseInt(json['sgst_amount']) ?? 0) +
        (parseInt(json['igst_amount']) ?? 0),
    totalAmount: parseInt(json['total_amount']) ?? 0,
    unitCost: parseInt(json['cost_snapshot']),
  );
}

class SaleTenderData {
  TenderType method;
  int amount;
  String? referenceNote;

  SaleTenderData({
    required this.method,
    required this.amount,
    this.referenceNote,
  });

  factory SaleTenderData.fromJson(Map<String, dynamic> json) => SaleTenderData(
    method: TenderType.fromString(json['method']),
    amount: parseInt(json['amount']) ?? 0,
    referenceNote: json['reference_note'],
  );

  Map<String, dynamic> toJson() => {
    'method': method.name,
    'amount': amount,
    if (referenceNote?.isNotEmpty ?? false) 'reference_note': referenceNote,
  };
}
