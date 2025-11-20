import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/product.dart';
import '../providers/product_controller_provider.dart';

/// Opens the modal bottom sheet
void showProductFormModal(
    BuildContext context,
    WidgetRef ref, {
      Product? existingProduct,
    }) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => ProductFormModal(existingProduct: existingProduct),
  );
}


class ProductFormModal extends ConsumerStatefulWidget {
  final Product? existingProduct;

  const ProductFormModal({super.key, this.existingProduct});

  @override
  ConsumerState<ProductFormModal> createState() =>
      _ProductFormModalState();
}

class _ProductFormModalState extends ConsumerState<ProductFormModal> {
  final _formKey = GlobalKey<FormState>();

  late String id;
  late String productId;
  late String name;
  late String serialNumber;
  late String uiaNumber;
  late String unitOfMeasure;
  late String section;
  late int currentStock;
  late int minStockAlert;
  late String location;
  late String imageUrl;
  late Map<String, dynamic> customNotes;

  @override
  void initState() {
    final p = widget.existingProduct;

    id = p?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    productId = p?.productId ?? '';
    name = p?.name ?? '';
    serialNumber = p?.serialNumber ?? '';
    uiaNumber = p?.uiaNumber ?? '';
    unitOfMeasure = p?.unitOfMeasure ?? '';
    section = p?.section ?? '';
    currentStock = p?.currentStock ?? 0;
    minStockAlert = p?.minStockAlert ?? 0;
    location = p?.location ?? '';
    imageUrl = p?.imageUrl ?? '';
    customNotes = p?.customNotes ?? {};

    super.initState();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final product = Product(
      id: id,
      productId: productId,
      name: name,
      serialNumber: serialNumber,
      uiaNumber: uiaNumber,
      unitOfMeasure: unitOfMeasure,
      section: section,
      currentStock: currentStock,
      minStockAlert: minStockAlert,
      location: location,
      imageUrl: imageUrl,
      customNotes: customNotes,
    );

    if (widget.existingProduct == null) {
      ref.read(productControllerProvider.notifier).addProduct(product);
    } else {
      ref.read(productControllerProvider.notifier).updateProduct(product);
    }

    Navigator.pop(context);
  }

  Widget _input(
      String label,
      String initialValue,
      Function(String) onSave, {
        String? Function(String?)? validator,
        List<TextInputFormatter>? formatters,
      }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      initialValue: initialValue,
      validator: validator,
      inputFormatters: formatters,
      onSaved: (v) => onSave(trimText(v)),
    );
  }

  Widget _numberInput(
      String label,
      int initialValue,
      Function(int) onSave, {
        String? Function(String?)? validator,
      }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      initialValue: initialValue.toString(),
      keyboardType: TextInputType.number,
      validator: validator,
      inputFormatters: [
        DigitsOnlyFormatter(),
      ],
      onSaved: (v) => onSave(int.tryParse(v ?? '0') ?? 0),
    );
  }



  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingProduct != null;
    final isLoading = ref.watch(productControllerProvider).isLoading;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              isEditing ? 'Edit Product' : 'New Product',
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  _input(
                    'Product ID',
                    productId,
                        (v) => productId = v,
                    validator: Validators.required,
                    formatters: [UpperCaseTextFormatter()],
                  ),

                  _input(
                    'Name',
                    name,
                        (v) => name = v,
                    validator: Validators.required,
                  ),

                  _input(
                    'Serial Number',
                    serialNumber,
                        (v) => serialNumber = v,
                    validator: Validators.required,
                    formatters: [UpperCaseTextFormatter()],
                  ),

                  _input(
                    'UIA Number',
                    uiaNumber,
                        (v) => uiaNumber = v,
                    validator: Validators.required,
                    formatters: [UpperCaseTextFormatter()],
                  ),

                  _input(
                    'Unit of Measure',
                    unitOfMeasure,
                        (v) => unitOfMeasure = v,
                    validator: Validators.required,
                    formatters: [UpperCaseTextFormatter()],
                  ),

                  _input(
                    'Section',
                    section,
                        (v) => section = v,
                    validator: Validators.required,
                    formatters: [UpperCaseTextFormatter()],
                  ),

                  _numberInput(
                    'Current Stock',
                    currentStock,
                        (v) => currentStock = v,
                    validator: Validators.positiveNumber,
                  ),

                  _numberInput(
                    'Min Stock Alert',
                    minStockAlert,
                        (v) => minStockAlert = v,
                    validator: (v) =>
                        Validators.minStockValid(v, currentStock.toString()),
                  ),

                  _input(
                    'Location',
                    location,
                        (v) => location = v,
                    validator: Validators.required,
                  ),

                  _input(
                    'Image URL',
                    imageUrl,
                        (v) => imageUrl = v,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

// IMAGE PICKER
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Product Image",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),

                // Image preview
                if (imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(imageUrl),
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: const Center(
                      child: Text(
                        "No image selected",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  icon: const Icon(Icons.image),
                  label: const Text("Select Image"),
                  onPressed: () async {
                    final picked = await ImagePickerHelper.pickImage();
                    if (picked != null) {
                      setState(() => imageUrl = picked);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: isLoading ? null : _save,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(isEditing ? 'Save Changes' : 'Add Product'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
