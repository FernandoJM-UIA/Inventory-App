import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';
import '../datasources/asset_firebase_datasource.dart';
import '../models/asset_model.dart';

/// Repository implementation using Firebase datasource
/// NOTE: Currently UNUSED in mock-only mode
class AssetRepositoryImpl implements AssetRepository {
  final AssetFirebaseDataSource dataSource;

  AssetRepositoryImpl(this.dataSource);

  @override
  Stream<List<Asset>> watchAllAssets() {
    return dataSource.watchAssets().map((models) {
      return models.map((m) => m.toEntity()).toList();
    });
  }

  @override
  Future<List<Asset>> getAllAssets() async {
    final models = await dataSource.getAssets();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addAsset(Asset asset) async {
    final model = AssetModel.fromEntity(asset);
    await dataSource.addAsset(model);
  }

  @override
  Future<void> updateAsset(Asset asset) async {
    final model = AssetModel.fromEntity(asset);
    await dataSource.updateAsset(model);
  }

  @override
  Future<void> deleteAsset(String id) async {
    await dataSource.deleteAsset(id);
  }
}
