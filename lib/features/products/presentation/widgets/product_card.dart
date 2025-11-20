import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/core/utils/dialogs.dart';
import 'package:inventory_ibero/features/products/presentation/screens/product_details_screen.dart';
import '../providers/product_controller_provider.dart';
import '../../domain/entities/product.dart';
import 'product_form_modal.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(productControllerProvider.notifier);

    final isLowStock = product.currentStock <= product.minStockAlert;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap:(){
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(product: product),
            ),
          );
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          product.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('ID: ${product.productId}  •  Section: ${product.section}'),
            const SizedBox(height: 4),
            Text('Location: ${product.location}'),
            const SizedBox(height: 6),
            Text(
              'Stock: ${product.currentStock} (Min: ${product.minStockAlert})',
              style: TextStyle(color: isLowStock ? Theme.of(context).colorScheme.error : Colors.grey.shade700),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Edit button
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: () {
                showProductFormModal(
                  context,
                  ref,
                  existingProduct: product,
                );
              },
            ),

            // Delete button
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () async {
                final confirm = await showCupertinoDeleteDialog(
                    context: context,
                    title: "Delete Product",
                    message: "Are you sure you want to delete `${product.name}`?",
                );

                if (confirm) {
                  await controller.deleteProduct(product.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Deleted "${product.name}"')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
