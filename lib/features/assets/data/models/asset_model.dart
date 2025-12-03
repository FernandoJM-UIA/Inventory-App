import '../../domain/entities/asset.dart';

class AssetModel extends Asset {
  const AssetModel({
    required super.id,
    required super.name,
    required super.serialNumber,
    required super.uiaNumber,
    required super.sectionId,
    required super.locationId,
    required super.unitOfMeasureId,
    required super.status,
    super.assignedUserId,
    super.authorizerName,
    super.assignedDate,
    super.deadlineDate,
    required super.imageUrl,
    required super.createdAt,
    super.customNotes,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      serialNumber: json['serialNumber'] ?? '',
      uiaNumber: json['uiaNumber'] ?? '',
      sectionId: json['sectionId'] ?? '',
      locationId: json['locationId'] ?? '',
      unitOfMeasureId: json['unitOfMeasureId'] ?? '',
      status: AssetStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => AssetStatus.available,
      ),
      assignedUserId: json['assignedUserId'],
      authorizerName: json['authorizerName'],
      assignedDate: json['assignedDate'] != null
          ? DateTime.parse(json['assignedDate'])
          : null,
      deadlineDate: json['deadlineDate'] != null
          ? DateTime.parse(json['deadlineDate'])
          : null,
      imageUrl: json['imageUrl'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      customNotes: json['customNotes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'serialNumber': serialNumber,
      'uiaNumber': uiaNumber,
      'sectionId': sectionId,
      'locationId': locationId,
      'unitOfMeasureId': unitOfMeasureId,
      'status': status.toString().split('.').last,
      'assignedUserId': assignedUserId,
      'authorizerName': authorizerName,
      'assignedDate': assignedDate?.toIso8601String(),
      'deadlineDate': deadlineDate?.toIso8601String(),
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'customNotes': customNotes,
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
      unitOfMeasureId: entity.unitOfMeasureId,
      status: entity.status,
      assignedUserId: entity.assignedUserId,
      authorizerName: entity.authorizerName,
      assignedDate: entity.assignedDate,
      deadlineDate: entity.deadlineDate,
      imageUrl: entity.imageUrl,
      createdAt: entity.createdAt,
      customNotes: entity.customNotes,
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
      unitOfMeasureId: unitOfMeasureId,
      status: status,
      assignedUserId: assignedUserId,
      authorizerName: authorizerName,
      assignedDate: assignedDate,
      deadlineDate: deadlineDate,
      imageUrl: imageUrl,
      createdAt: createdAt,
      customNotes: customNotes,
    );
  }
}
