import '../entities/asset.dart';

abstract class AssetRepository {
  /// Stream of all assets
  Stream<List<Asset>> watchAllAssets();

  /// Get all assets once
  Future<List<Asset>> getAllAssets();

  /// Add a new asset
  Future<void> addAsset(Asset asset);

  /// Update an existing asset
  Future<void> updateAsset(Asset asset);

  /// Delete an asset by ID
  Future<void> deleteAsset(String id);
}
