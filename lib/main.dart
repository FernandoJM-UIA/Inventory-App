import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';  // make sure this imports InventoryIberoApp

void main() {
  runApp(
    const ProviderScope(
      child: InventoryIberoApp(),
    ),
  );
}
