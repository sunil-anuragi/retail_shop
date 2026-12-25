import 'package:retail_shop/util/json_parse.dart';

/// Who changed what, and when.
class AuditData {
  String event;
  String userName;
  String? entityType;
  int? entityId;
  Map<String, dynamic> oldValues;
  Map<String, dynamic> newValues;
  DateTime? createdAt;

  AuditData({
    required this.event,
    this.userName = '',
    this.entityType,
    this.entityId,
    this.oldValues = const {},
    this.newValues = const {},
    this.createdAt,
  });

  /// `catalog.product_updated` reads as "Catalog product updated".
  String get label {
    final String text = event.replaceAll(RegExp('[._]'), ' ');
    return text.isEmpty ? '' : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  factory AuditData.fromJson(Map<String, dynamic> json) => AuditData(
    event: '${json['event'] ?? ''}',
    userName: json['user'] is Map ? '${json['user']['name'] ?? ''}' : 'System',
    entityType: parseText(json['entity_type']),
    entityId: parseInt(json['entity_id']),
    oldValues: _values(json['old_values']),
    newValues: _values(json['new_values']),
    createdAt: parseDate(json['created_at'])?.toLocal(),
  );

  static Map<String, dynamic> _values(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : {};
}
