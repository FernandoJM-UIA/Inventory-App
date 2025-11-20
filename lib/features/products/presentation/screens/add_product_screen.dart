import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/presentation/controllers/product_controller.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';

import '../providers/product_controller_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Inputs
  final TextEditingController productId = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController serialNumber = TextEditingController();
  final TextEditingController uiaNumber = TextEditingController();
  final TextEditingController unitOfMeasure = TextEditingController();
  final TextEditingController section = TextEditingController();
  final TextEditingController currentStock = TextEditingController(text: "0");
  final TextEditingController minStockAlert = TextEditingController(text: "0");
  final TextEditingController location = TextEditingController();

  @override
  void dispose() {
    productId.dispose();
    name.dispose();
    serialNumber.dispose();
    uiaNumber.dispose();
    unitOfMeasure.dispose();
    section.dispose();
    currentStock.dispose();
    minStockAlert.dispose();
    location.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(productControllerProvider.notifier);

    final product = Product(
      id: "", // Firestore will generate
      productId: productId.text.trim(),
      name: name.text.trim(),
      serialNumber: serialNumber.text.trim(),
      uiaNumber: uiaNumber.text.trim(),
      unitOfMeasure: unitOfMeasure.text.trim(),
      section: section.text.trim(),
      currentStock: int.tryParse(currentStock.text) ?? 0,
      minStockAlert: int.tryParse(minStockAlert.text) ?? 0,
      location: location.text.trim(),
    );

    await controller.addProduct(product);

    if (mounted) Navigator.pop(context);
  }

  Widget _field(String label, TextEditingController c, {bool number = false}) {
    return TextFormField(
      controller: c,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
      v == null || v.trim().isEmpty ? "Required" : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(productControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field("Product ID", productId),
              _field("Name", name),
              _field("Serial Number", serialNumber),
              _field("UIA Number", uiaNumber),
              _field("Unit of Measure", unitOfMeasure),
              _field("Section", section),
              _field("Current Stock", currentStock, number: true),
              _field("Min Stock Alert", minStockAlert, number: true),
              _field("Location", location),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : _save,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Save Product"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
