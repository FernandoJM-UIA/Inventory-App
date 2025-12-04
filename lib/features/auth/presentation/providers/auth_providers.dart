import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/core/providers/storage_providers.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/auth_mock_datasource.dart';
import '../controllers/auth_controller.dart';

final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  return AuthMockDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authDataSourceProvider),
    ref.watch(localStorageServiceProvider),
  );
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
