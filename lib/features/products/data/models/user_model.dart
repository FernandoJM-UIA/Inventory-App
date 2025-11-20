import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

class UserProfileModel {
  final String uid;
  final String role;
  final String fullName;
  final String department;
  final String employeeId;
  final String authorizingDirector;
  final String extension;
  final String building;
  final String level;

  UserProfileModel({
    required this.uid,
    required this.role,
    required this.fullName,
    required this.department,
    required this.employeeId,
    this.authorizingDirector = 'N/A',
    this.extension = 'N/A',
    this.building = 'N/A',
    this.level = 'N/A',
  });

  /// -------- FIREBASE -> MODEL --------
  factory UserProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return UserProfileModel(
      uid: doc.id,
      role: data['role'] ?? '',
      fullName: data['fullName'] ?? '',
      department: data['department'] ?? '',
      employeeId: data['employeeId'] ?? '',
      authorizingDirector: data['authorizingDirector'] ?? 'N/A',
      extension: data['extension'] ?? 'N/A',
      building: data['building'] ?? 'N/A',
      level: data['level'] ?? 'N/A',
    );
  }

  /// -------- MODEL -> FIREBASE --------
  Map<String, dynamic> toFirestore() {
    return {
      'role': role,
      'fullName': fullName,
      'department': department,
      'employeeId': employeeId,
      'authorizingDirector': authorizingDirector,
      'extension': extension,
      'building': building,
      'level': level,
    };
  }

  /// -------- MODEL -> ENTITY --------
  UserProfile toEntity() {
    return UserProfile(
      uid: uid,
      role: role,
      fullName: fullName,
      department: department,
      employeeId: employeeId,
      authorizingDirector: authorizingDirector,
      extension: extension,
      building: building,
      level: level,
    );
  }

  /// -------- ENTITY -> MODEL --------
  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      uid: entity.uid,
      role: entity.role,
      fullName: entity.fullName,
      department: entity.department,
      employeeId: entity.employeeId,
      authorizingDirector: entity.authorizingDirector,
      extension: entity.extension,
      building: entity.building,
      level: entity.level,
    );
  }
}
