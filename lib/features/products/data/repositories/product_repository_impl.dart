import 'package:inventory_ibero/features/products/data/datasources/product_firebase_datasource.dart';
import 'package:inventory_ibero/features/products/data/models/product_model.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';
import 'package:inventory_ibero/features/products/domain/repositories/product_repository.dart';

/// Implementation of ProductRepository that connects:
/// Domain → DataSource (Firestore) → UI
class ProductRepositoryImpl implements ProductRepository {
  final ProductFirebaseDataSource dataSource;

  ProductRepositoryImpl({required this.dataSource});

  // ────────────────────────────────────────────────
  // Helpers for converting between Entity ↔ Model
  // ────────────────────────────────────────────────

  ProductModel _toModel(Product entity) {
    return ProductModel(
      id: entity.id,
      productId: entity.productId,
      name: entity.name,
      serialNumber: entity.serialNumber,
      uiaNumber: entity.uiaNumber,
      unitOfMeasure: entity.unitOfMeasure,
      section: entity.section,
      currentStock: entity.currentStock,
      minStockAlert: entity.minStockAlert,
      location: entity.location,
      imageUrl: entity.imageUrl,
      customNotes: entity.customNotes,
    );
  }

  Product _toEntity(ProductModel model) {
    return Product(
      id: model.id,
      productId: model.productId,
      name: model.name,
      serialNumber: model.serialNumber,
      uiaNumber: model.uiaNumber,
      unitOfMeasure: model.unitOfMeasure,
      section: model.section,
      currentStock: model.currentStock,
      minStockAlert: model.minStockAlert,
      location: model.location,
      imageUrl: model.imageUrl,
      customNotes: model.customNotes,
    );
  }

  // ────────────────────────────────────────────────
  // Repository Implementation
  // ────────────────────────────────────────────────

  @override
  Future<List<Product>> getAllProducts() async {
    final models = await dataSource.getProducts();
    return models.map(_toEntity).toList();
  }

  @override
  Stream<List<Product>> watchAllProducts() {
    return dataSource
        .watchProducts()
        .map((models) => models.map(_toEntity).toList());
  }

  @override
  Future<void> addProduct(Product product) async {
    final model = _toModel(product);
    await dataSource.addProduct(model);
  }

  @override
  Future<void> updateProduct(Product product) async {
    final model = _toModel(product);
    await dataSource.updateProduct(model);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await dataSource.deleteProduct(productId);
  }
}
