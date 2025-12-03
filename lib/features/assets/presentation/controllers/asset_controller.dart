import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';

abstract class AssetState {
  const AssetState();
  bool get isLoading => this is AssetLoading;
}

class AssetInitial extends AssetState {
  const AssetInitial();
}

class AssetLoading extends AssetState {
  const AssetLoading();
}

class AssetLoaded extends AssetState {
  final List<Asset> assets;
  const AssetLoaded(this.assets);
}

class AssetError extends AssetState {
  final String message;
  const AssetError(this.message);
}

class AssetController extends StateNotifier<AssetState> {
  final AssetRepository _repository;

  AssetController(this._repository) : super(const AssetInitial()) {
    loadAssets();
  }

  Future<void> loadAssets({AssetStatus? status, String? locationId}) async {
    state = const AssetLoading();
    try {
      final assets = await _repository.getAssets(status: status, locationId: locationId);
      state = AssetLoaded(assets);
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> addAsset(Asset asset) async {
    try {
      await _repository.addAsset(asset);
      await loadAssets(); // Reload to reflect changes
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> updateAsset(Asset asset) async {
    try {
      await _repository.updateAsset(asset);
      await loadAssets(); // Reload to reflect changes
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> deleteAsset(String id) async {
    try {
      await _repository.deleteAsset(id);
      await loadAssets();
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> batchAssignAssets(List<String> assetIds, String userId, DateTime? deadline, String notes) async {
    try {
      await _repository.batchAssignAssets(assetIds, userId, deadline, notes);
      await loadAssets();
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> returnAsset(String assetId, String notes) async {
    try {
      await _repository.returnAsset(assetId, notes);
      await loadAssets();
    } catch (e) {
      state = AssetError(e.toString());
    }
  }
}
