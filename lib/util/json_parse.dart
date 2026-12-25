/// Laravel sends decimals as strings ("12.00") and integers as numbers.
int? parseInt(dynamic v) =>
    v is int
        ? v
        : v is num
        ? v.toInt()
        : int.tryParse('${v ?? ''}') ?? double.tryParse('${v ?? ''}')?.toInt();

double? parseDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

DateTime? parseDate(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> parseList<T>(dynamic v, T Function(Map<String, dynamic>) fromJson) =>
    v is List
        ? v.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList()
        : <T>[];
