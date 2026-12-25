import 'package:retail_shop/util/json_parse.dart';

class SyncStatusModel {
  int pendingConflicts;
  List<SyncBatchData> recentBatches;

  SyncStatusModel({this.pendingConflicts = 0, this.recentBatches = const []});

  factory SyncStatusModel.fromJson(Map<String, dynamic> json) =>
      SyncStatusModel(
        pendingConflicts: parseInt(json['pending_conflicts']) ?? 0,
        recentBatches: parseList(
          json['recent_batches'],
          SyncBatchData.fromJson,
        ),
      );
}

class SyncBatchData {
  int? id;
  int totalItems;
  int createdItems;
  int rejectedItems;
  DateTime? createdAt;

  SyncBatchData({
    this.id,
    this.totalItems = 0,
    this.createdItems = 0,
    this.rejectedItems = 0,
    this.createdAt,
  });

  factory SyncBatchData.fromJson(Map<String, dynamic> json) => SyncBatchData(
    id: parseInt(json['id']),
    totalItems: parseInt(json['total_items']) ?? 0,
    createdItems: parseInt(json['created_items']) ?? 0,
    rejectedItems: parseInt(json['rejected_items']) ?? 0,
    createdAt: parseDate(json['created_at'])?.toLocal(),
  );
}
