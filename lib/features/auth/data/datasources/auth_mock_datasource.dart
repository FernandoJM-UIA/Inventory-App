import 'package:inventory_ibero/features/auth/domain/entities/user.dart';
import 'package:inventory_ibero/features/auth/data/models/user_model.dart';

abstract class AuthDataSource {
  Future<UserModel> login(String email, String password);
}

class AuthMockDataSource implements AuthDataSource {
  @override
  Future<UserModel> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'admin@example.com' && password == 'password') {
      return const UserModel(
        id: '1',
        email: 'admin@example.com',
        firstName: 'Admin',
        lastName: 'User',
        role: UserRole.admin,
        photoUrl: 'https://placehold.co/150x150/png',
      );
    } else if (email == 'employee@example.com' && password == 'password') {
      return const UserModel(
        id: '2',
        email: 'employee@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.employee,
        photoUrl: 'https://placehold.co/150x150/png',
      );
    } else {
      throw Exception('Invalid credentials');
    }
  }
}
