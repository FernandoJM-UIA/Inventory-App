import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/presentation/controllers/product_controller.dart';
import 'package:inventory_ibero/features/products/presentation/controllers/product_state.dart';
import 'product_repository_provider.dart';

final productControllerProvider =
StateNotifierProvider<ProductController, ProductState>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductController(repository);
});
