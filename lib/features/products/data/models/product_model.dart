import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';

class ProductModel {
  final String id;
  final String productId;
  final String name;
  final String serialNumber;
  final String uiaNumber;
  final String unitOfMeasure;
  final String section;
  final int currentStock;
  final int minStockAlert;
  final String location;
  final String imageUrl;
  final Map<String, dynamic> customNotes;

  ProductModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.serialNumber,
    required this.uiaNumber,
    required this.unitOfMeasure,
    required this.section,
    required this.currentStock,
    required this.minStockAlert,
    required this.location,
    this.imageUrl = '',
    this.customNotes = const {},
  });

  // -----------------------------
  // FIRESTORE -> MODEL
  // -----------------------------
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return ProductModel(
      id: doc.id,
      productId: data['product_id'] ?? '',
      name: data['name'] ?? '',
      serialNumber: data['serial_number'] ?? '',
      uiaNumber: data['uia_number'] ?? '',
      unitOfMeasure: data['unit_of_measure'] ?? '',
      section: data['section'] ?? '',
      currentStock: (data['current_stock'] is int)
          ? data['current_stock']
          : int.tryParse(data['current_stock']?.toString() ?? '0') ?? 0,
      minStockAlert: (data['min_stock_alert'] is int)
          ? data['min_stock_alert']
          : int.tryParse(data['min_stock_alert']?.toString() ?? '0') ?? 0,
      location: data['location'] ?? '',
      imageUrl: data['image_url'] ?? '',
      customNotes: data['custom_notes'] is Map
          ? Map<String, dynamic>.from(data['custom_notes'])
          : {},
    );
  }

  // -----------------------------
  // MODEL -> FIRESTORE
  // -----------------------------
  Map<String, dynamic> toFirestore() {
    return {
      'product_id': productId,
      'name': name,
      'serial_number': serialNumber,
      'uia_number': uiaNumber,
      'unit_of_measure': unitOfMeasure,
      'section': section,
      'current_stock': currentStock,
      'min_stock_alert': minStockAlert,
      'location': location,
      'image_url': imageUrl,
      'custom_notes': customNotes,
      'last_updated': FieldValue.serverTimestamp(),
    };
  }

  // -----------------------------
  // ENTITY -> MODEL
  // -----------------------------
  factory ProductModel.fromEntity(Product entity) {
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

  // -----------------------------
  // MODEL -> ENTITY
  // -----------------------------
  Product toEntity() {
    return Product(
      id: id,
      productId: productId,
      name: name,
      serialNumber: serialNumber,
      uiaNumber: uiaNumber,
      unitOfMeasure: unitOfMeasure,
      section: section,
      currentStock: currentStock,
      minStockAlert: minStockAlert,
      location: location,
      imageUrl: imageUrl,
      customNotes: customNotes,
    );
  }
}
