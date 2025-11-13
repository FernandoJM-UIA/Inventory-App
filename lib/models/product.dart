import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id; // Document ID (optional on creation)
  final String productId; // Primary unique identifier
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

  Product({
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

  // Factory constructor for Firestore conversion
  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      productId: data['product_id'] ?? 'N/A',
      name: data['name'] ?? 'No Name',
      serialNumber: data['serial_number'] ?? 'N/A',
      uiaNumber: data['uia_number'] ?? 'N/A',
      unitOfMeasure: data['unit_of_measure'] ?? 'unit',
      section: data['section'] ?? 'Uncategorized',
      currentStock: (data['current_stock'] is int) ? data['current_stock'] : (data['current_stock'] ?? 0),
      minStockAlert: (data['min_stock_alert'] is int) ? data['min_stock_alert'] : (data['min_stock_alert'] ?? 10),
      location: data['location'] ?? 'Unknown',
      imageUrl: data['image_url'] ?? '',
      customNotes: data['custom_notes'] is Map ? data['custom_notes'] : {},
    );
  }

  // Helper method for adding/editing products to Firestore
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
}