import 'package:equatable/equatable.dart';

enum UserRole { admin, employee, guest }

class User extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final UserRole role;
  final String? photoUrl;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [id, email, firstName, lastName, role, photoUrl];
}
