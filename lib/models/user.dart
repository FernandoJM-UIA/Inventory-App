import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String role; // 'admin' or 'user'
  final String fullName;
  final String department;
  final String employeeId;

  // New fields from your report:
  final String authorizingDirector;
  final String extension;
  final String building;
  final String level;

  UserProfile({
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

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      role: data['role'] ?? 'user',
      fullName: data['full_name'] ?? 'N/A',
      department: data['department'] ?? 'N/A',
      employeeId: data['employee_id'] ?? 'N/A',
      authorizingDirector: data['authorizing_director'] ?? 'N/A',
      extension: data['extension'] ?? 'N/A',
      building: data['building'] ?? 'N/A',
      level: data['level'] ?? 'N/A',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'role': role,
      'full_name': fullName,
      'department': department,
      'employee_id': employeeId,
      'authorizing_director': authorizingDirector,
      'extension': extension,
      'building': building,
      'level': level,
    };
  }
}