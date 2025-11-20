import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../assets/domain/entities/asset.dart';
import '../../../assets/presentation/providers/asset_providers.dart';
import './dashboard_state.dart';

class DashboardController extends StateNotifier<DashboardState> {
  final Ref ref;

  DashboardController(this.ref) : super(const DashboardState()) {
    _init();
  }

  void _init() {
    // Listen to the stream of assets and update stats automatically
    ref.listen<AsyncValue<List<Asset>>>(
      assetsStreamProvider,
      (prev, next) {
        next.whenData((assets) {
          _calculateStats(assets);
        });
      },
      fireImmediately: true,
    );
  }

  void _calculateStats(List<Asset> assets) {
    if (assets.isEmpty) {
      state = state.copyWith(
        totalAssets: 0,
        assignedAssets: 0,
        availableAssets: 0,
        maintenanceAssets: 0,
        isLoading: false,
      );
      return;
    }

    final assignedCount =
        assets.where((a) => a.status == AssetStatus.assigned).length;
    final availableCount =
        assets.where((a) => a.status == AssetStatus.available).length;
    final maintenanceCount =
        assets.where((a) => a.status == AssetStatus.maintenance).length;

    state = state.copyWith(
      totalAssets: assets.length,
      assignedAssets: assignedCount,
      availableAssets: availableCount,
      maintenanceAssets: maintenanceCount,
      isLoading: false,
    );
  }
}
