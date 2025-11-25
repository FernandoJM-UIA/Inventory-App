import '../../domain/entities/asset_history_log.dart';

class AssetHistoryLogModel extends AssetHistoryLog {
  const AssetHistoryLogModel({
    required super.id,
    required super.assetId,
    required super.action,
    required super.performedByUserId,
    super.targetUserId,
    required super.timestamp,
    required super.notes,
  });

  factory AssetHistoryLogModel.fromJson(Map<String, dynamic> json) {
    return AssetHistoryLogModel(
      id: json['id'] ?? '',
      assetId: json['assetId'] ?? '',
      action: AssetAction.values.firstWhere(
        (e) => e.toString().split('.').last == json['action'],
        orElse: () => AssetAction.audit,
      ),
      performedByUserId: json['performedByUserId'] ?? '',
      targetUserId: json['targetUserId'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'assetId': assetId,
      'action': action.toString().split('.').last,
      'performedByUserId': performedByUserId,
      'targetUserId': targetUserId,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory AssetHistoryLogModel.fromEntity(AssetHistoryLog entity) {
    return AssetHistoryLogModel(
      id: entity.id,
      assetId: entity.assetId,
      action: entity.action,
      performedByUserId: entity.performedByUserId,
      targetUserId: entity.targetUserId,
      timestamp: entity.timestamp,
      notes: entity.notes,
    );
  }
}
