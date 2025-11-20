import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product.dart';
import '../providers/product_controller_provider.dart';
import '../widgets/product_form_modal.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(productControllerProvider.notifier);

    final isLowStock = product.currentStock <= product.minStockAlert;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              showProductFormModal(
                context,
                ref,
                existingProduct: product,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              final confirm = await showCupertinoDialog<bool>(
                context: context,
                builder: (_) => CupertinoAlertDialog(
                  title: const Text("Delete Product"),
                  content: Text(
                      "Are you sure you want to delete '${product.name}'?"),
                  actions: [
                    CupertinoDialogAction(
                      child: const Text("Cancel"),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                    CupertinoDialogAction(
                      isDestructiveAction: true,
                      child: const Text("Delete"),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ],
                ),
              ) ?? false;

              if (confirm) {
                await controller.deleteProduct(product.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: product.imageUrl.isNotEmpty
                  ? Image.file(
                File(product.imageUrl),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              )
                  : Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image_not_supported,
                    size: 80, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 20),

            /// NAME
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            /// ID + SECTION
            Text(
              "ID: ${product.productId}  •  Section: ${product.section}",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            /// CARD: STOCK
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: ListTile(
                title: const Text(
                  "Stock",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Current: ${product.currentStock}\nMinimum alert: ${product.minStockAlert}",
                  style: TextStyle(
                    color: isLowStock
                        ? Theme.of(context).colorScheme.error
                        : Colors.black87,
                  ),
                ),
                trailing: Icon(
                  isLowStock ? Icons.warning_amber_rounded : Icons.check_circle,
                  color: isLowStock
                      ? Theme.of(context).colorScheme.error
                      : Colors.green,
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// INFO SECTION
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow("Serial Number", product.serialNumber),
                    _infoRow("UIA Number", product.uiaNumber),
                    _infoRow("Unit of Measure", product.unitOfMeasure),
                    _infoRow("Location", product.location),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// CUSTOM NOTES
            if (product.customNotes.isNotEmpty)
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Custom Notes",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),

                      ...product.customNotes.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text("${e.key}: ${e.value}"),
                      )),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
              child: Text(
                label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 16),
              )),
          Expanded(
              child: Text(
                value,
                style: const TextStyle(fontSize: 16),
              )),
        ],
      ),
    );
  }
}
