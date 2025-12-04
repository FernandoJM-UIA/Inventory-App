import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_storage_service.dart';
import '../services/shared_prefs_storage_service.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return SharedPrefsStorageService();
});

final localStorageInitProvider = FutureProvider<void>((ref) async {
  final service = ref.read(localStorageServiceProvider);
  await service.init();
});
