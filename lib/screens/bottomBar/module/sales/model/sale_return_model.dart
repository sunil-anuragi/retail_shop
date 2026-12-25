import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/json_parse.dart';

/// Credit note for items taken back.
class SaleReturnData {
  String creditNoteNumber;
  int refundAmount;
  String refundMethod;
  String? reason;
  DateTime? createdAt;

  /// Sale item id to quantity returned, in thousandths.
  Map<int, int> quantities;

  SaleReturnData({
    required this.creditNoteNumber,
    required this.refundAmount,
    this.refundMethod = 'cash',
    this.reason,
    this.createdAt,
    this.quantities = const {},
  });

  factory SaleReturnData.fromJson(Map<String, dynamic> json) => SaleReturnData(
    creditNoteNumber: '${json['credit_note_number'] ?? ''}',
    refundAmount: parseInt(json['total_refund_amount']) ?? 0,
    refundMethod: '${json['refund_method'] ?? 'cash'}',
    reason: parseText(json['reason']),
    createdAt: parseDate(json['created_at'])?.toLocal(),
    quantities: {
      for (final e in parseList(
        json['items'],
        (e) => (parseInt(e['sale_item_id']) ?? 0, parseMilli(e['quantity'])),
      ))
        e.$1: e.$2,
    },
  );
}

/// One bill line while a return is being filled in.
class ReturnLine {
  final SaleItemData item;
  final int leftMilli;
  int quantityMilli = 0;
  bool isDamaged = false;

  ReturnLine(this.item, this.leftMilli);

  /// Rounded the same way as `SalesReturnService`.
  int get refund =>
      item.quantityMilli == 0
          ? 0
          : ((item.totalAmount * 1000 / item.quantityMilli).round() *
                  quantityMilli /
                  1000)
              .round();
}
