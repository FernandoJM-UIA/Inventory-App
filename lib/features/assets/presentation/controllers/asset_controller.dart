import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';
import 'asset_state.dart';

class AssetController extends StateNotifier<AssetState> {
  final AssetRepository repository;

  AssetController(this.repository) : super(const AssetState());

  Future<void> addAsset(Asset asset) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.addAsset(asset);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateAsset(Asset asset) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.updateAsset(asset);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> deleteAsset(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.deleteAsset(id);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}
