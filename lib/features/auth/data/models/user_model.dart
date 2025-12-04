import 'package:inventory_ibero/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.firstName,
    required super.lastName,
    required super.role,
    super.photoUrl,
    super.departmentId,
    super.buildingId,
    super.levelId,
    super.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == json['role'],
        orElse: () => UserRole.employee,
      ),
      photoUrl: json['photoUrl'],
      departmentId: json['departmentId'],
      buildingId: json['buildingId'],
      levelId: json['levelId'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role.toString().split('.').last,
      'photoUrl': photoUrl,
      'departmentId': departmentId,
      'buildingId': buildingId,
      'levelId': levelId,
      'isActive': isActive,
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      role: user.role,
      photoUrl: user.photoUrl,
      departmentId: user.departmentId,
      buildingId: user.buildingId,
      levelId: user.levelId,
      isActive: user.isActive,
    );
  }

  User toEntity() {
    return User(
      id: id,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
      photoUrl: photoUrl,
      departmentId: departmentId,
      buildingId: buildingId,
      levelId: levelId,
      isActive: isActive,
    );
  }
}
