import '../models/asset_model.dart';
import '../models/asset_history_log_model.dart';

abstract class AssetDataSource {
  Future<List<AssetModel>> getAssets();
  Future<void> addAsset(AssetModel asset);
  Future<void> updateAsset(AssetModel asset);
  Future<List<AssetHistoryLogModel>> getAssetHistory(String assetId);
  Future<void> logHistory(AssetHistoryLogModel log);
}
