import 'package:flutter/material.dart';

/// Payment methods accepted by `POST sales`.
enum TenderType {
  cash('Cash', Icons.payments_outlined),
  upi('UPI', Icons.qr_code_2_rounded),
  card('Card', Icons.credit_card_rounded),
  credit('Credit', Icons.menu_book_rounded);

  const TenderType(this.label, this.icon);

  final String label;
  final IconData icon;

  static TenderType fromString(String? value) => TenderType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => TenderType.cash,
  );
}
