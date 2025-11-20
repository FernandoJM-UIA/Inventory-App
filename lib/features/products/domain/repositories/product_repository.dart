import 'package:inventory_ibero/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  /// Stream of all products (live updates from Firebase or any DB)
  Stream<List<Product>> watchAllProducts();

  /// Fetches products once (not streaming)
  Future<List<Product>> getAllProducts();

  /// Add a new product
  Future<void> addProduct(Product product);

  /// Update an existing product
  Future<void> updateProduct(Product product);

  /// Delete by product ID or Firestore document ID
  Future<void> deleteProduct(String productId);
}
