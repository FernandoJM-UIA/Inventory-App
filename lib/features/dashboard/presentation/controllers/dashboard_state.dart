import 'package:equatable/equatable.dart';
import '../../../products/domain/entities/product.dart';

class DashboardState extends Equatable {
  final int totalProducts;
  final int lowStockProducts;
  final Product? mostStockedProduct;
  final Product? lowestStockProduct;
  final bool isLoading;

  const DashboardState({
    this.totalProducts = 0,
    this.lowStockProducts = 0,
    this.mostStockedProduct,
    this.lowestStockProduct,
    this.isLoading = true,
  });

  DashboardState copyWith({
    int? totalProducts,
    int? lowStockProducts,
    Product? mostStockedProduct,
    Product? lowestStockProduct,
    bool? isLoading,
  }) {
    return DashboardState(
      totalProducts: totalProducts ?? this.totalProducts,
      lowStockProducts: lowStockProducts ?? this.lowStockProducts,
      mostStockedProduct: mostStockedProduct ?? this.mostStockedProduct,
      lowestStockProduct: lowestStockProduct ?? this.lowestStockProduct,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
    totalProducts,
    lowStockProducts,
    mostStockedProduct,
    lowestStockProduct,
    isLoading,
  ];
}
