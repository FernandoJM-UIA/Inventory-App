import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/data/datasources/product_firebase_datasource.dart';

import 'firebase_core_provider.dart';

final productDataSourceProvider =
Provider<ProductFirebaseDataSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final appId = ref.watch(appIdProvider);

  return ProductFirebaseDataSource(
    firestore: firestore,
    appId: appId,
  );
});
