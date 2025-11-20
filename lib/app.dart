import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/products/presentation/screens/product_list_screen.dart';

class InventoryIberoApp extends StatelessWidget {
  const InventoryIberoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: "Inventory Ibero",
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.deepPurple,
        ),

        routes: {
          "/": (_) => const DashboardScreen(),
          "/products": (_) => const ProductListScreen(),
        },
      ),
    );
  }
}
