import 'package:retail_shop/util/json_parse.dart';

/// A manager or owner allowing one discount above the limit of the user.
class DiscountApproval {
  final String token;
  final String approver;
  final double percent;
  final DateTime _receivedAt = DateTime.now();

  DiscountApproval({
    required this.token,
    required this.approver,
    required this.percent,
  });

  /// The server allows 15 minutes. Counting on this device, and a little less,
  /// keeps a wrong device clock from mattering.
  bool get isExpired =>
      DateTime.now().difference(_receivedAt) > const Duration(minutes: 14);

  factory DiscountApproval.fromJson(
    Map<String, dynamic> json,
    double percent,
  ) => DiscountApproval(
    token: json['approval_token'],
    approver: parseText(json['approver']) ?? 'Manager',
    percent: percent,
  );
}
