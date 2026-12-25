import 'package:retail_shop/screens/bottomBar/module/billing/model/cart_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/json_parse.dart';

/// A finished bill that the server has not confirmed yet.
class PendingSale {
  /// Sent as `client_txn_id`; lets the server spot a bill it already has.
  final String clientTxnId;
  final DateTime createdAt;
  final int? shopId;
  final String counterCode;
  final int? customerId;
  final String customerName;
  final List<CartItem> items;
  final double discountPercent;
  final String discountReason;
  final List<SaleTenderData> tenders;
  final int finalAmount;

  /// Why the server refused it. Null while it is only waiting to be sent.
  String? error;

  PendingSale({
    required this.clientTxnId,
    required this.createdAt,
    required this.items,
    required this.tenders,
    required this.finalAmount,
    this.shopId,
    this.counterCode = 'A',
    this.customerId,
    this.customerName = 'Walk-in customer',
    this.discountPercent = 0,
    this.discountReason = '',
    this.error,
  });

  /// Body for `POST sales`.
  Map<String, dynamic> toSaleApi() => {
    ...toSyncApi(),
    'counter_code': counterCode,
    if (discountPercent > 0) 'discount_percentage': discountPercent,
    if (discountReason.isNotEmpty) 'discount_reason': discountReason,
  };

  /// One entry of `sales` for `POST sync/sales`.
  Map<String, dynamic> toSyncApi() => {
    'client_txn_id': clientTxnId,
    'client_created_at': createdAt.toUtc().toIso8601String(),
    if (customerId != null) 'customer_id': customerId,
    'items': items.map((e) => e.toApi()).toList(),
    'tenders': tenders.map((e) => e.toJson()).toList(),
  };

  factory PendingSale.fromJson(Map<String, dynamic> json) => PendingSale(
    clientTxnId: json['client_txn_id'],
    createdAt: parseDate(json['created_at']) ?? DateTime.now(),
    shopId: parseInt(json['shop_id']),
    counterCode: '${json['counter_code'] ?? 'A'}',
    customerId: parseInt(json['customer_id']),
    customerName: '${json['customer_name']}',
    items: parseList(json['items'], CartItem.fromJson),
    discountPercent: parseDouble(json['discount_percent']) ?? 0,
    discountReason: '${json['discount_reason'] ?? ''}',
    tenders: parseList(json['tenders'], SaleTenderData.fromJson),
    finalAmount: parseInt(json['final_amount']) ?? 0,
    error: json['error'],
  );

  Map<String, dynamic> toJson() => {
    'client_txn_id': clientTxnId,
    'created_at': createdAt.toIso8601String(),
    'shop_id': shopId,
    'counter_code': counterCode,
    'customer_id': customerId,
    'customer_name': customerName,
    'items': items.map((e) => e.toJson()).toList(),
    'discount_percent': discountPercent,
    'discount_reason': discountReason,
    'tenders': tenders.map((e) => e.toJson()).toList(),
    'final_amount': finalAmount,
    'error': error,
  };
}
