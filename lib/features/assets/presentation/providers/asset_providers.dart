import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/asset_repository.dart';
import '../../data/repositories/asset_repository_impl.dart';
import '../../data/datasources/asset_datasource.dart';
import '../../data/datasources/asset_in_memory_datasource.dart';
import '../controllers/asset_controller.dart';
import '../controllers/history_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// DataSource Provider - Easy to swap with Firebase later
final assetDataSourceProvider = Provider<AssetDataSource>((ref) {
  return AssetInMemoryDataSource();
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
