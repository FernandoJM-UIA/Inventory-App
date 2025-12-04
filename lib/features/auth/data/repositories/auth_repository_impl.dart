import 'dart:convert';
import 'package:inventory_ibero/core/services/local_storage_service.dart';
import 'package:inventory_ibero/features/auth/data/models/user_model.dart';
import 'package:inventory_ibero/features/auth/domain/entities/user.dart';
import 'package:inventory_ibero/features/auth/domain/repositories/auth_repository.dart';
import 'package:inventory_ibero/features/auth/data/datasources/auth_mock_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource dataSource;
  final LocalStorageService storageService;
  User? _currentUser;
  static const String _userKey = 'current_user';

  AuthRepositoryImpl(this.dataSource, this.storageService);

  @override
  Future<User> login(String email, String password) async {
    final userModel = await dataSource.login(email, password);
    _currentUser = userModel;
    await storageService.saveString(_userKey, jsonEncode(userModel.toJson()));
    return userModel;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    await storageService.remove(_userKey);
  }

  @override
  Future<User?> getCurrentUser() async {
    if (_currentUser != null) return _currentUser;

    final userJson = await storageService.getString(_userKey);
    if (userJson != null) {
      try {
        final userMap = jsonDecode(userJson);
        _currentUser = UserModel.fromJson(userMap);
      } catch (e) {
        await storageService.remove(_userKey);
      }
    }
    return _currentUser;
  }
}
