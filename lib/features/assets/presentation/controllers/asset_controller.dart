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

  Future<void> loadAssets({AssetStatus? status, String? locationId, String? searchQuery, bool sortAscending = false}) async {
    state = const AssetLoading();
    try {
      var assets = await _repository.getAssets(status: status, locationId: locationId);
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        assets = assets.where((a) {
          return a.name.toLowerCase().contains(query) ||
                 a.uiaNumber.toLowerCase().contains(query) ||
                 a.serialNumber.toLowerCase().contains(query);
        }).toList();
      }

      // Sort by Created Date
      assets.sort((a, b) {
        if (sortAscending) {
          return a.createdAt.compareTo(b.createdAt);
        } else {
          return b.createdAt.compareTo(a.createdAt);
        }
      });

      state = AssetLoaded(assets);
    } catch (e) {
      state = AssetError(e.toString());
    }
  }

  Future<void> sortAssets(bool ascending) async {
    // We need to keep track of current filters. For now, we'll reload.
    // Ideally, state should hold the filter params.
    // Assuming the UI re-calls loadAssets with all params, or we just sort the current loaded list if possible.
    // But to be safe and consistent with previous implementation:
    if (state is AssetLoaded) {
       final currentAssets = (state as AssetLoaded).assets;
       final sortedAssets = List<Asset>.from(currentAssets);
       sortedAssets.sort((a, b) {
        if (ascending) {
          return a.createdAt.compareTo(b.createdAt);
        } else {
          return b.createdAt.compareTo(a.createdAt);
        }
      });
      state = AssetLoaded(sortedAssets);
    }
  }

  Future<void> searchAssets(String query) async {
    // Re-load with current filters (if any) + new query
    // Note: Ideally we should keep track of current filters in the state or controller
    // For now, we'll just reload with the query, assuming filters are handled by the UI calling loadAssets
    await loadAssets(searchQuery: query);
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
    await updateAssetStatus(assetId, AssetStatus.available, notes);
  }

  Future<void> updateAssetStatus(String assetId, AssetStatus newStatus, String notes) async {
    try {
      await _repository.updateAssetStatus(assetId, newStatus, notes);
      await loadAssets();
    } catch (e) {
      state = AssetError(e.toString());
    }
  }
}
