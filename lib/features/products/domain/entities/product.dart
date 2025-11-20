class Product {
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
}
