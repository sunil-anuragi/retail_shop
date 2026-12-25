/// Laravel sends decimals as strings ("12.00") and integers as numbers.
int? parseInt(dynamic v) =>
    v is int
        ? v
        : v is num
        ? v.toInt()
        : int.tryParse('${v ?? ''}') ?? double.tryParse('${v ?? ''}')?.toInt();

double? parseDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

String? parseText(dynamic v) => v == null || '$v'.isEmpty ? null : '$v';

/// A decimal such as "2.500" in thousandths.
int parseMilli(dynamic v) => ((parseDouble(v) ?? 0) * 1000).round();

DateTime? parseDate(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> parseList<T>(dynamic v, T Function(Map<String, dynamic>) fromJson) =>
    v is List
        ? v.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList()
        : <T>[];

/// A calendar day. The time and zone the server adds must not move it.
DateTime? parseDay(dynamic v) {
  final String text = '${v ?? ''}';
  return text.length < 10 ? null : DateTime.tryParse(text.substring(0, 10));
}
