import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/util/json_parse.dart';

/// Whose account is shown. [path] is [ApiUrl.customers] or [ApiUrl.suppliers].
class LedgerParty {
  final String path;
  final int id;
  final String name;

  const LedgerParty(this.path, this.id, this.name);

  bool get isCustomer => path == ApiUrl.customers;
}

class LedgerEntry {
  String type;

  /// Paise. Above zero adds to what is owed, below zero takes away.
  int amount;
  int balanceAfter;
  String? notes;
  DateTime? createdAt;

  LedgerEntry({
    required this.type,
    this.amount = 0,
    this.balanceAfter = 0,
    this.notes,
    this.createdAt,
  });

  String get label => switch (type) {
    'opening' => 'Opening balance',
    'payment_receipt' || 'payment' => 'Payment',
    'purchase' => 'Purchase',
    'adjustment' => 'Correction',
    'sale_return_credit' => 'Returned items',
    _ when type.contains('sale') => 'Bill on credit',
    _ => type.replaceAll('_', ' ').capitalizeFirstLetter(),
  };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
    type: '${json['type'] ?? ''}',
    amount: parseInt(json['amount']) ?? 0,
    balanceAfter: parseInt(json['balance_after']) ?? 0,
    notes: parseText(json['notes']),
    createdAt: parseDate(json['created_at'])?.toLocal(),
  );
}

extension on String {
  String capitalizeFirstLetter() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
