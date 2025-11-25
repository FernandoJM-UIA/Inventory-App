import '../../../../core/errors/failures.dart';
import '../entities/asset.dart';
import '../entities/asset_history_log.dart';

abstract class AssetRepository {
  Future<List<Asset>> getAssets();
  Future<void> addAsset(Asset asset);
  Future<void> updateAsset(Asset asset);
  Future<List<AssetHistoryLog>> getAssetHistory(String assetId);
  Future<void> logHistory(AssetHistoryLog log);
}
