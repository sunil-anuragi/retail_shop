import 'package:retail_shop/util/json_parse.dart';

/// All amounts are in paise.
class ShiftData {
  int id;
  int? userId;
  String userName;
  int openingCash;
  int? closingCash;

  /// What the drawer should hold. Worked out live while the shift is open.
  int expectedCash;
  int? variance;
  String? notes;
  bool isOpen;
  DateTime? openedAt;
  DateTime? closedAt;

  ShiftData({
    required this.id,
    this.userId,
    this.userName = '',
    this.openingCash = 0,
    this.closingCash,
    this.expectedCash = 0,
    this.variance,
    this.notes,
    this.isOpen = false,
    this.openedAt,
    this.closedAt,
  });

  factory ShiftData.fromJson(Map<String, dynamic> json) => ShiftData(
    id: parseInt(json['id'])!,
    userId: parseInt(json['user_id']),
    userName: json['user'] is Map ? '${json['user']['name'] ?? ''}' : '',
    openingCash: parseInt(json['opening_cash']) ?? 0,
    closingCash: parseInt(json['closing_cash']),
    expectedCash: parseInt(json['expected_cash']) ?? 0,
    variance: parseInt(json['variance']),
    notes: parseText(json['notes']),
    isOpen: json['status'] == 'open',
    openedAt: parseDate(json['opened_at'])?.toLocal(),
    closedAt: parseDate(json['closed_at'])?.toLocal(),
  );
}
