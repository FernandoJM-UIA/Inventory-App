import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/asset_repository_mock.dart';
import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';
import '../controllers/asset_controller.dart';
import '../controllers/asset_state.dart';

// Use Mock Repository for now
final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return AssetRepositoryMock();
});

final assetsStreamProvider = StreamProvider.autoDispose<List<Asset>>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return repository.watchAllAssets();
});

final assetControllerProvider =
    StateNotifierProvider<AssetController, AssetState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return AssetController(repository);
});
