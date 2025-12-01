import '../../../../core/errors/failures.dart';
import '../../domain/entities/asset.dart';
import '../../domain/entities/asset_history_log.dart';
import '../../domain/repositories/asset_repository.dart';
import '../datasources/asset_datasource.dart';
import '../models/asset_model.dart';
import '../models/asset_history_log_model.dart';

class AssetRepositoryImpl implements AssetRepository {
  final AssetDataSource dataSource;

  AssetRepositoryImpl({required this.dataSource});

  @override
  Future<List<Asset>> getAssets({AssetStatus? status, String? locationId}) async {
    try {
      final models = await dataSource.getAssets(status: status, locationId: locationId);
      return models;
    } catch (e) {
      throw const ServerFailure('Failed to fetch assets');
    }
  }

  @override
  Future<void> addAsset(Asset asset) async {
    try {
      final model = AssetModel.fromEntity(asset);
      await dataSource.addAsset(model);
    } catch (e) {
      throw const ServerFailure('Failed to add asset');
    }
  }

  @override
  Future<void> updateAsset(Asset asset) async {
    try {
      final model = AssetModel.fromEntity(asset);
      await dataSource.updateAsset(model);
    } catch (e) {
      throw const ServerFailure('Failed to update asset');
    }
  }

  @override
  Future<void> deleteAsset(String id) async {
    try {
      await dataSource.deleteAsset(id);
    } catch (e) {
      throw const ServerFailure('Failed to delete asset');
    }
  }

  @override
  Future<List<AssetHistoryLog>> getAssetHistory(String assetId) async {
    try {
      final models = await dataSource.getAssetHistory(assetId);
      return models;
    } catch (e) {
      throw const ServerFailure('Failed to fetch asset history');
    }
  }

  @override
  Future<void> logHistory(AssetHistoryLog log) async {
    try {
      final model = AssetHistoryLogModel.fromEntity(log);
      await dataSource.logHistory(model);
    } catch (e) {
      throw const ServerFailure('Failed to log history');
    }
  }
}
