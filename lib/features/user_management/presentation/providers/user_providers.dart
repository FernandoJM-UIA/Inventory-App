import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/user_management/domain/repositories/user_repository.dart';
import 'package:inventory_ibero/features/user_management/data/repositories/user_repository_impl.dart';
import 'package:inventory_ibero/features/user_management/data/datasources/user_datasource.dart';
import '../controllers/user_controller.dart';

final userDataSourceProvider = Provider<UserDataSource>((ref) {
  return UserMockDataSource();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(userDataSourceProvider));
});

final userControllerProvider = StateNotifierProvider<UserController, UserState>((ref) {
  return UserController(ref.watch(userRepositoryProvider));
});
