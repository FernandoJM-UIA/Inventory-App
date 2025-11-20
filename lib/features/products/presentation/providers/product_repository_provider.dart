import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/data/repositories/product_repository_impl.dart';
import 'package:inventory_ibero/features/products/domain/repositories/product_repository.dart';
import 'package:inventory_ibero/features/products/domain/repositories/product_repository_mock.dart';

import 'product_datasource_provider.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryMock();
});
