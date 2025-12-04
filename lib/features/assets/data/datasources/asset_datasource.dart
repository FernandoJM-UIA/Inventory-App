import '../../domain/entities/asset.dart';
import '../models/asset_model.dart';
import '../models/asset_history_log_model.dart';

abstract class AssetDataSource {
  Future<List<AssetModel>> getAssets({AssetStatus? status, String? locationId});
  Future<void> addAsset(AssetModel asset);
  Future<void> updateAsset(AssetModel asset);
  Future<void> deleteAsset(String id); // Added delete support
  Future<List<AssetHistoryLogModel>> getAssetHistory(String assetId);
  Future<List<AssetHistoryLogModel>> getHistoryByUserId(String userId);
  Future<List<AssetHistoryLogModel>> getRecentHistory({int limit = 5});
  Future<void> logHistory(AssetHistoryLogModel log);
}
