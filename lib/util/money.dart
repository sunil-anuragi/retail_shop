import 'package:intl/intl.dart';

/// Money is held as an integer number of paise everywhere, like the backend.
class Money {
  static final NumberFormat _full = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// ₹1,25,000.00
  static String format(int paise) => _full.format(paise / 100);

  /// Drops ".00" when there are no paise.
  static String short(int paise) =>
      (paise % 100 == 0 ? _whole : _full).format(paise / 100);

  /// "12.5" to 1250. Null when the text is not a valid amount.
  static int? parse(String text) {
    final String clean = text.replaceAll(RegExp(r'[₹,\s]'), '');
    if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(clean)) return null;
    final List<String> parts = clean.split('.');
    final String fraction = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    return int.parse(parts[0]) * 100 + int.parse(fraction);
  }

  /// Text for an editable amount field.
  static String input(int paise) =>
      paise % 100 == 0 ? '${paise ~/ 100}' : (paise / 100).toStringAsFixed(2);
}

/// Quantity is held in thousandths because the backend stores 3 decimals.
class Quantity {
  static String format(int milli) => (milli / 1000)
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'\.?0+$'), '');

  static int? parse(String text) {
    final double? value = double.tryParse(text.trim());
    if (value == null || !value.isFinite || value < 0) return null;
    return (value * 1000).round();
  }
}
