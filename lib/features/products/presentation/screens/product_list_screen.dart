import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/products_stream_provider.dart';
import '../providers/product_controller_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_modal.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showProductFormModal(context, ref); // <-- FIXED
        },
        child: const Icon(Icons.add),
      ),

      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No products yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            itemBuilder: (_, i) {
              final product = products[i];

              return GestureDetector(
                onTap: () {
                  showProductFormModal(
                    context,
                    ref,
                    existingProduct: product, // <-- FIXED
                  );
                },
                onLongPress: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete Product'),
                      content: Text('Delete "${product.name}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    ref.read(productControllerProvider.notifier)
                        .deleteProduct(product.id);
                  }
                },
                child: ProductCard(product: product),
              );
            },
          );
        },
        loading: () =>
        const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Error: $error')),
      ),
    );
  }
}
