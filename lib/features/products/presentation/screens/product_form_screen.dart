import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/products/presentation/controllers/product_controller.dart';
import 'package:inventory_ibero/features/products/domain/entities/product.dart';
import '../providers/product_controller_provider.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final Product? existingProduct;

  const ProductFormScreen({
    super.key,
    this.existingProduct,
  });

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController productId;
  late TextEditingController name;
  late TextEditingController serialNumber;
  late TextEditingController uiaNumber;
  late TextEditingController unitOfMeasure;
  late TextEditingController section;
  late TextEditingController currentStock;
  late TextEditingController minStockAlert;
  late TextEditingController location;

  @override
  void initState() {
    super.initState();

    final p = widget.existingProduct;

    productId = TextEditingController(text: p?.productId ?? "");
    name = TextEditingController(text: p?.name ?? "");
    serialNumber = TextEditingController(text: p?.serialNumber ?? "");
    uiaNumber = TextEditingController(text: p?.uiaNumber ?? "");
    unitOfMeasure = TextEditingController(text: p?.unitOfMeasure ?? "");
    section = TextEditingController(text: p?.section ?? "");
    currentStock =
        TextEditingController(text: (p?.currentStock ?? 0).toString());
    minStockAlert =
        TextEditingController(text: (p?.minStockAlert ?? 0).toString());
    location = TextEditingController(text: p?.location ?? "");
  }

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

  Widget _field(String label, TextEditingController c,
      {bool number = false}) {
    return TextFormField(
      controller: c,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
      v == null || v.trim().isEmpty ? "Required field" : null,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(productControllerProvider.notifier);

    final existing = widget.existingProduct;

    final product = Product(
      id: existing?.id ?? "",
      productId: productId.text.trim(),
      name: name.text.trim(),
      serialNumber: serialNumber.text.trim(),
      uiaNumber: uiaNumber.text.trim(),
      unitOfMeasure: unitOfMeasure.text.trim(),
      section: section.text.trim(),
      currentStock: int.tryParse(currentStock.text) ?? 0,
      minStockAlert: int.tryParse(minStockAlert.text) ?? 0,
      location: location.text.trim(),
      imageUrl: existing?.imageUrl ?? "",
      customNotes: existing?.customNotes ?? {},
    );

    if (existing == null) {
      await notifier.addProduct(product);
    } else {
      await notifier.updateProduct(product);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(productControllerProvider).isLoading;

    final title =
    widget.existingProduct == null ? "Add Product" : "Edit Product";

    return Scaffold(
      appBar: AppBar(title: Text(title)),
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
                    : const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
