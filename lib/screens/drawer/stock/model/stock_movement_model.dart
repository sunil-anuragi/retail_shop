import 'package:retail_shop/util/json_parse.dart';

class StockMovementData {
  String type;

  /// Thousandths. Below zero left the shop.
  int quantityMilli;
  String productName;
  String userName;
  String? reason;
  DateTime? createdAt;

  StockMovementData({
    required this.type,
    this.quantityMilli = 0,
    this.productName = '',
    this.userName = '',
    this.reason,
    this.createdAt,
  });

  String get label => switch (type) {
    'opening' => 'Opening stock',
    'sale' => 'Sold',
    'sale_return' => 'Returned by a customer',
    'purchase' => 'Bought',
    'adjustment' => 'Stock fixed',
    'void_reversal' => 'Bill void',
    _ => type.replaceAll('_', ' '),
  };

  factory StockMovementData.fromJson(Map<String, dynamic> json) =>
      StockMovementData(
        type: '${json['type'] ?? ''}',
        quantityMilli: parseMilli(json['quantity']),
        productName:
            json['product'] is Map ? '${json['product']['name'] ?? ''}' : '',
        userName: json['user'] is Map ? '${json['user']['name'] ?? ''}' : '',
        reason: parseText(json['reason']),
        createdAt: parseDate(json['created_at'])?.toLocal(),
      );
}
