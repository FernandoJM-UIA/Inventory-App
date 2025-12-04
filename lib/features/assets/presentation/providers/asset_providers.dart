import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';
import '../../data/repositories/asset_repository_impl.dart';
import '../../data/datasources/asset_datasource.dart';
import '../../data/datasources/asset_local_datasource.dart';
import '../../../../core/providers/storage_providers.dart';
import '../controllers/asset_controller.dart';
import '../controllers/history_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/services/scanner_service.dart';

// DataSource Provider - Swapped to Local Storage
final assetDataSourceProvider = Provider<AssetDataSource>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return AssetLocalDataSource(storage);
});

// Repository Provider
final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  final dataSource = ref.watch(assetDataSourceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  return AssetRepositoryImpl(
    dataSource: dataSource,
    authRepository: authRepository,
  );
});

// Controllers
final assetControllerProvider = StateNotifierProvider<AssetController, AssetState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return AssetController(repository);
});

final historyControllerProvider = StateNotifierProvider<HistoryController, HistoryState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return HistoryController(repository);
});

final userHistoryControllerProvider = StateNotifierProvider<HistoryController, HistoryState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return HistoryController(repository);
});

final userAssetsProvider = FutureProvider.family<List<Asset>, String>((ref, userId) async {
  final repository = ref.watch(assetRepositoryProvider);
  return repository.getAssetsByUserId(userId);
});

final scannerServiceProvider = Provider<ScannerService>((ref) {
  return ScannerService();
});
