import '../entities/asset.dart';
import '../entities/asset_history_log.dart';

abstract class AssetRepository {
  Future<List<Asset>> getAssets({AssetStatus? status, String? locationId});
  Future<void> addAsset(Asset asset);
  Future<void> updateAsset(Asset asset);
  Future<void> deleteAsset(String id); // Added delete support
  Future<List<AssetHistoryLog>> getAssetHistory(String assetId);
  Future<void> logHistory(AssetHistoryLog log);
  Future<void> batchAssignAssets(List<String> assetIds, String userId, DateTime? deadline, String notes);
  Future<void> returnAsset(String assetId, String notes);
  Future<void> updateAssetStatus(String assetId, AssetStatus newStatus, String notes);
  Future<List<Asset>> getAssetsByUserId(String userId);
  Future<Map<String, int>> getAssetStats();
  Future<List<AssetHistoryLog>> getHistoryByUserId(String userId);
  Future<List<AssetHistoryLog>> getRecentHistory({int limit = 5});
}
