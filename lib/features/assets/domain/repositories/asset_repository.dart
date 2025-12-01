import '../entities/asset.dart';
import '../entities/asset_history_log.dart';

abstract class AssetRepository {
  Future<List<Asset>> getAssets({AssetStatus? status, String? locationId});
  Future<void> addAsset(Asset asset);
  Future<void> updateAsset(Asset asset);
  Future<void> deleteAsset(String id); // Added delete support
  Future<List<AssetHistoryLog>> getAssetHistory(String assetId);
  Future<void> logHistory(AssetHistoryLog log);
}
