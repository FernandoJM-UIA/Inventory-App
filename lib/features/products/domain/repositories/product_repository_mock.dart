import 'dart:async';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';
import 'package:inventory_ibero/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryMock implements ProductRepository {
  final _controller = StreamController<List<Product>>.broadcast();
  final List<Product> _products = [];

  ProductRepositoryMock() {
    _seedMockData();
    _emit();
  }

  /// -------------------------
  /// Initial mock data
  /// -------------------------
  void _seedMockData() {
    _products.addAll([
      Product(
        id: '1',
        productId: 'PRD-001',
        name: 'Laptop Dell Latitude',
        serialNumber: 'SN123456',
        uiaNumber: 'UIA-001',
        unitOfMeasure: 'Piece',
        section: 'Computers',
        currentStock: 10,
        minStockAlert: 3,
        location: 'Lab 1',
        imageUrl: '',
        customNotes: {'status': 'Working'},
      ),
      Product(
        id: '2',
        productId: 'PRD-002',
        name: 'Router Cisco',
        serialNumber: 'SN789012',
        uiaNumber: 'UIA-002',
        unitOfMeasure: 'Piece',
        section: 'Networking',
        currentStock: 5,
        minStockAlert: 2,
        location: 'Networking Room',
        imageUrl: '',
        customNotes: {'status': 'Configured'},
      ),
      Product(
        id: '3',
        productId: 'PRD-003',
        name: 'Monitor Samsung 24"',
        serialNumber: 'SN456789',
        uiaNumber: 'UIA-003',
        unitOfMeasure: 'Piece',
        section: 'Displays',
        currentStock: 15,
        minStockAlert: 4,
        location: 'Storage',
        imageUrl: '',
        customNotes: {'status': 'New'},
      ),
    ]);
  }

  void _emit() {
    _controller.add(List.unmodifiable(_products));
  }

  /// -------------------------
  /// INTERFACE IMPLEMENTATION
  /// -------------------------

  /// Live stream
  @override
  Stream<List<Product>> watchAllProducts() => _controller.stream;

  /// Fetch once
  @override
  Future<List<Product>> getAllProducts() async {
    return List.unmodifiable(_products);
  }

  /// Add product
  @override
  Future<void> addProduct(Product product) async {
    _products.add(product);
    _emit();
  }

  /// Update product
  @override
  Future<void> updateProduct(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      _emit();
    }
  }

  /// Delete product
  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
    _emit();
  }
}
