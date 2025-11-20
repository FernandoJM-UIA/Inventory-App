import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';

import 'product_repository_provider.dart';

final productsStreamProvider =
StreamProvider.autoDispose<List<Product>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.watchAllProducts();
});
