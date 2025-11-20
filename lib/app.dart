import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/assets/presentation/screens/asset_list_screen.dart';

class InventoryIberoApp extends StatelessWidget {
  const InventoryIberoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Inventory Ibero",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),

      routes: {
        "/": (_) => const DashboardScreen(),
        "/assets": (_) => const AssetListScreen(),
      },
    );
  }
}
