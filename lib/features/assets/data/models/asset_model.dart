import '../../domain/entities/asset.dart';

class AssetModel {
  final String id;
  final String name;
  final String serialNumber;
  final String uiaNumber;
  final String sectionId;
  final String locationId;
  final String unitOfMeasure;
  final String? assignedUserId;
  final DateTime? assignedDate;
  final String imageUrl;
  final String customNotes;
  final AssetStatus status;
  final DateTime createdAt;

  AssetModel({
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

  /// Deserialize from generic Map (Firebase-agnostic)
  factory AssetModel.fromMap(Map<String, dynamic> data, String id) {
    return AssetModel(
      id: id,
      name: data['name'] ?? '',
      serialNumber: data['serial_number'] ?? '',
      uiaNumber: data['uia_number'] ?? '',
      sectionId: data['section_id'] ?? '',
      locationId: data['location_id'] ?? '',
      unitOfMeasure: data['unit_of_measure'] ?? '',
      assignedUserId: data['assigned_user_id'],
      assignedDate: data['assigned_date'] != null 
          ? DateTime.tryParse(data['assigned_date'].toString())
          : null,
      imageUrl: data['image_url'] ?? '',
      customNotes: data['custom_notes'] ?? '',
      status: AssetStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'available'),
        orElse: () => AssetStatus.available,
      ),
      createdAt: data['created_at'] != null
          ? DateTime.tryParse(data['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Serialize to generic Map (Firebase-agnostic)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'serial_number': serialNumber,
      'uia_number': uiaNumber,
      'section_id': sectionId,
      'location_id': locationId,
      'unit_of_measure': unitOfMeasure,
      'assigned_user_id': assignedUserId,
      'assigned_date': assignedDate?.toIso8601String(),
      'image_url': imageUrl,
      'custom_notes': customNotes,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AssetModel.fromEntity(Asset entity) {
    return AssetModel(
      id: entity.id,
      name: entity.name,
      serialNumber: entity.serialNumber,
      uiaNumber: entity.uiaNumber,
      sectionId: entity.sectionId,
      locationId: entity.locationId,
      unitOfMeasure: entity.unitOfMeasure,
      assignedUserId: entity.assignedUserId,
      assignedDate: entity.assignedDate,
      imageUrl: entity.imageUrl,
      customNotes: entity.customNotes,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }

  Asset toEntity() {
    return Asset(
      id: id,
      name: name,
      serialNumber: serialNumber,
      uiaNumber: uiaNumber,
      sectionId: sectionId,
      locationId: locationId,
      unitOfMeasure: unitOfMeasure,
      assignedUserId: assignedUserId,
      assignedDate: assignedDate,
      imageUrl: imageUrl,
      customNotes: customNotes,
      status: status,
      createdAt: createdAt,
    );
  }
}
