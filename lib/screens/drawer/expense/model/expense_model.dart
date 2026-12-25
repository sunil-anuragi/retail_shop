import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/util/json_parse.dart';

class ExpenseData {
  /// Same list as the website.
  static const List<String> categories = [
    'Tea & Refreshments',
    'Packaging Materials',
    'Electricity & Utilities',
    'Store Cleaning & Hygiene',
    'Staff Daily Allowance',
    'Printer Rolls & Stationery',
    'Miscellaneous',
  ];

  int id;
  String category;

  /// Paise.
  int amount;
  PaymentMethod method;
  DateTime? date;
  String? notes;
  bool isCancelled;
  String? cancelReason;

  ExpenseData({
    required this.id,
    required this.category,
    this.amount = 0,
    this.method = PaymentMethod.cash,
    this.date,
    this.notes,
    this.isCancelled = false,
    this.cancelReason,
  });

  factory ExpenseData.fromJson(Map<String, dynamic> json) => ExpenseData(
    id: parseInt(json['id'])!,
    category: '${json['category'] ?? ''}',
    amount: parseInt(json['amount']) ?? 0,
    method: PaymentMethod.fromString(json['payment_method']),
    date: parseDay(json['expense_date']),
    notes: parseText(json['notes']),
    isCancelled: json['is_cancelled'] == true,
    cancelReason: parseText(json['cancel_reason']),
  );
}
