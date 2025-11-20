enum AssetStatus {
  available,
  assigned,
  damaged,
  maintenance,
  retired,
}

class Asset {
  final String id;
  final String name; // e.g., "MacBook Pro M1"

  // Identification
  final String serialNumber;
  final String uiaNumber; // barcode or QR string

  // Categorization
  final String sectionId; // stored by ID, not text
  final String locationId; // stored by ID, not text
  final String unitOfMeasure; // e.g. Unit, Box, Piece

  // Assignment Logic
  final String? assignedUserId; // null = in storage, uid = assigned
  final DateTime? assignedDate;

  // Meta & Visuals
  final String imageUrl;
  final String customNotes; // simple String
  final AssetStatus status; // Available, Assigned, Damaged
  final DateTime createdAt;

  Asset({
    required this.id,
    required this.name,
    required this.serialNumber,
    required this.uiaNumber,
    required this.sectionId,
    required this.locationId,
    required this.unitOfMeasure,
    this.assignedUserId,
    this.assignedDate,
    this.imageUrl = '',
    this.customNotes = '',
    this.status = AssetStatus.available,
    required this.createdAt,
  });

  Asset copyWith({
    String? id,
    String? name,
    String? serialNumber,
    String? uiaNumber,
    String? sectionId,
    String? locationId,
    String? unitOfMeasure,
    String? assignedUserId,
    DateTime? assignedDate,
    String? imageUrl,
    String? customNotes,
    AssetStatus? status,
    DateTime? createdAt,
  }) {
    return Asset(
      id: id ?? this.id,
      name: name ?? this.name,
      serialNumber: serialNumber ?? this.serialNumber,
      uiaNumber: uiaNumber ?? this.uiaNumber,
      sectionId: sectionId ?? this.sectionId,
      locationId: locationId ?? this.locationId,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      assignedDate: assignedDate ?? this.assignedDate,
      imageUrl: imageUrl ?? this.imageUrl,
      customNotes: customNotes ?? this.customNotes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
