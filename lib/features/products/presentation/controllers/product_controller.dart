import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';
import 'package:inventory_ibero/features/products/domain/repositories/product_repository.dart';

import '../providers/product_repository_provider.dart';
import 'product_state.dart';

class ProductController extends StateNotifier<ProductState> {
  final ProductRepository repository;

  ProductController(this.repository) : super(const ProductState());

  Future<void> addProduct(Product product) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.addProduct(product);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
    state = state.copyWith(isLoading: false);
  }

  Future<void> updateProduct(Product product) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.updateProduct(product);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
    state = state.copyWith(isLoading: false);
  }

  Future<void> deleteProduct(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.deleteProduct(id);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
    state = state.copyWith(isLoading: false);
  }
}
