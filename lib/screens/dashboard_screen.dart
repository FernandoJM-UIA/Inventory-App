import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../state/app_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = ChangeNotifierProvider.of(context);
    final userFullName = appState.userProfile?.fullName ?? 'Staff';

    // Fetch all products to calculate metrics (Future is used for one-time calculation)
    final productsFuture = db
        .collection('artifacts')
        .doc(appId)
        .collection('public')
        .doc('data')
        .collection('products')
        .get();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back, ${userFullName.split(' ').first}',
            style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            'Inventory Summary and Key Metrics',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Theme.of(context).textTheme.bodySmall!.color),
          ),
          const Divider(height: 30),

          FutureBuilder<QuerySnapshot>(
            future: productsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error loading data: ${snapshot.error}', style: TextStyle(color: Theme.of(context).colorScheme.error)));
              }

              final products = snapshot.data!.docs.map((doc) => Product.fromFirestore(doc)).toList();

              // --- KPI Calculations ---
              final totalProducts = products.length;
              final lowStockCount = products.where((p) => p.currentStock <= p.minStockAlert).length;
              final totalUnits = products.fold<int>(0, (sum, p) => sum + p.currentStock);

              // --- Responsive Grid Layout ---
              return LayoutBuilder(
                builder: (context, constraints) {
                  // Adjust crossAxisCount based on screen width
                  final crossAxisCount = constraints.maxWidth < 600 ? 1 : (constraints.maxWidth < 900 ? 2 : 3);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        // Adjust aspect ratio for better look on different screens
                        childAspectRatio: crossAxisCount == 1 ? 3 : 1.5,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildMetricCard(
                            context,
                            title: 'Total Unique Products',
                            value: totalProducts.toString(),
                            icon: Icons.inventory_2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          _buildMetricCard(
                            context,
                            title: 'Total Units in Stock',
                            value: totalUnits.toString(),
                            icon: Icons.layers,
                            color: Colors.blueGrey.shade700,
                          ),
                          _buildMetricCard(
                            context,
                            title: 'Low Stock Alert',
                            value: lowStockCount.toString(),
                            icon: Icons.warning_amber_rounded,
                            color: lowStockCount > 0 ? Theme.of(context).colorScheme.error : Colors.green.shade700,
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                      Text(
                        'Low Stock Items (${lowStockCount})',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Divider(),

                      // List of Low Stock Items
                      _buildLowStockList(context, products.where((p) => p.currentStock <= p.minStockAlert).toList()),

                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildMetricCard(
      BuildContext context, {
        required String title,
        required String value,
        required IconData icon,
        required Color color,
      }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockList(BuildContext context, List<Product> lowStockProducts) {
    if (lowStockProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 16.0),
        child: Text('Great job! No items are currently below minimum stock thresholds.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lowStockProducts.length,
      itemBuilder: (context, index) {
        final product = lowStockProducts[index];
        return Card(
          color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.5),
          margin: const EdgeInsets.symmetric(vertical: 6.0),
          child: ListTile(
            leading: Icon(Icons.warning, color: Theme.of(context).colorScheme.error),
            title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Stock: ${product.currentStock} / Min: ${product.minStockAlert}'),
            trailing: Text(
              'Location: ${product.location}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            // onTap to open edit modal (optional, but good UX)
          ),
        );
      },
    );
  }
}