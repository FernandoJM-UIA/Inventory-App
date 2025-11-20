import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../products/domain/entities/product.dart';
import './dashboard_state.dart';
import '../../../products/presentation/providers/products_stream_provider.dart';

class DashboardController extends StateNotifier<DashboardState> {
  final Ref ref;

  DashboardController(this.ref) : super(const DashboardState()) {
    _init();
  }

  void _init() {
    ref.listen<AsyncValue<List<Product>>>(
      productsStreamProvider,
          (prev, next) {
        next.whenData((products) {
          _calculateStats(products);
        });
      },
    );
  }

  void _calculateStats(List<Product> products) {
    if (products.isEmpty) {
      state = state.copyWith(
        totalProducts: 0,
        lowStockProducts: 0,
        mostStockedProduct: null,
        lowestStockProduct: null,
        isLoading: false,
      );
      return;
    }

    final sortedByStock = [...products]
      ..sort((a, b) => b.currentStock.compareTo(a.currentStock));

    final lowStockCount =
        products.where((p) => p.currentStock <= p.minStockAlert).length;

    state = state.copyWith(
      totalProducts: products.length,
      lowStockProducts: lowStockCount,
      mostStockedProduct: sortedByStock.first,
      lowestStockProduct: sortedByStock.last,
      isLoading: false,
    );
  }
}
