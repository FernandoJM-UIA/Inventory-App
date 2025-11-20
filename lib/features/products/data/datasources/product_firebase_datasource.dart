import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

/// DataSource responsible for direct Firestore I/O for products.
/// Uses the collection path:
/// artifacts / <appId> / public / data / products
class ProductFirebaseDataSource {
  final FirebaseFirestore firestore;
  final String appId;

  ProductFirebaseDataSource({
    required this.firestore,
    required this.appId,
  });

  CollectionReference<Map<String, dynamic>> get _productsRef =>
      firestore
          .collection('artifacts')
          .doc(appId)
          .collection('public')
          .doc('data')
          .collection('products');

  /// Fetch all products once (non-stream)
  Future<List<ProductModel>> getProducts() async {
    try {
      final snapshot = await _productsRef.get();
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow; // let repository or higher level wrap/handle the error
    }
  }

  /// Watch products realtime as a stream (useful for UI)
  Stream<List<ProductModel>> watchProducts() {
    return _productsRef.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  /// Add a new product. If the product has an empty id, Firestore will create it.
  Future<String> addProduct(ProductModel product) async {
    try {
      final docRef = await _productsRef.add(product.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing product. Requires product.id to be non-empty.
  Future<void> updateProduct(ProductModel product) async {
    final id = product.id;
    if (id.isEmpty) {
      throw ArgumentError.value(id, 'product.id', 'Product id is required for update');
    }

    try {
      await _productsRef.doc(id).update(product.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a product by document id
  Future<void> deleteProduct(String id) async {
    try {
      await _productsRef.doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}
