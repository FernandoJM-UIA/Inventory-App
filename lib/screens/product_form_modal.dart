import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../state/app_state.dart';

class ProductFormModal extends StatefulWidget {
  final Product? product; // Null for Add, non-null for Edit

  const ProductFormModal({super.key, this.product});

  @override
  State<ProductFormModal> createState() => _ProductFormModalState();
}

class _ProductFormModalState extends State<ProductFormModal> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _uiaController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _minAlertController = TextEditingController();

  // Dropdown State
  String? _selectedSection;
  final List<String> _sections = [
    'Stationary', 'Audio/Video Equipment', 'Furniture', 'IT Hardware',
    'Consumables', 'Tools', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _initializeForm(widget.product!);
    }
  }

  void _initializeForm(Product product) {
    _nameController.text = product.name;
    _idController.text = product.productId;
    _serialController.text = product.serialNumber;
    _uiaController.text = product.uiaNumber;
    _locationController.text = product.location;
    _stockController.text = product.currentStock.toString();
    _minAlertController.text = product.minStockAlert.toString();
    _selectedSection = product.section;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _serialController.dispose();
    _uiaController.dispose();
    _locationController.dispose();
    _stockController.dispose();
    _minAlertController.dispose();
    super.dispose();
  }

  // --- Form Submission Logic ---
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final isNewProduct = widget.product == null;
    final Product newProductData = Product(
      id: isNewProduct ? '' : widget.product!.id,
      productId: _idController.text.trim(),
      name: _nameController.text.trim(),
      serialNumber: _serialController.text.trim(),
      uiaNumber: _uiaController.text.trim(),
      unitOfMeasure: 'unit', // Hardcoded for simplicity
      section: _selectedSection!,
      currentStock: int.parse(_stockController.text.trim()),
      minStockAlert: int.parse(_minAlertController.text.trim()),
      location: _locationController.text.trim(),
    );

    final collectionRef = db.collection('artifacts').doc(appId).collection('public').doc('data').collection('products');
    String message;

    try {
      if (isNewProduct) {
        // CREATE: Add new document
        await collectionRef.add(newProductData.toFirestore());
        message = 'Product "${newProductData.name}" added successfully.';
      } else {
        // UPDATE: Update existing document
        await collectionRef.doc(widget.product!.id).update(newProductData.toFirestore());
        message = 'Product "${newProductData.name}" updated successfully.';
      }

      // Close modal and show success message
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save product: $e'), backgroundColor: Theme.of(context).colorScheme.error),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Responsive UI Builders ---

  Widget _buildTextField(
      BuildContext context, {
        required TextEditingController controller,
        required String label,
        required IconData icon,
        bool isNumeric = false,
        bool isRequired = true,
      }) {
    // Determine the width based on screen size for responsive wrapping
    final screenWidth = MediaQuery.of(context).size.width;
    // On small screens, take full width; on large screens, take 48% (two columns)
    final width = screenWidth > 600 ? screenWidth * 0.48 : double.infinity;

    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextFormField(
          controller: controller,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          enabled: !_isLoading,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
            contentPadding: const EdgeInsets.all(12),
          ),
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'This field is required.';
            }
            if (isNumeric && value != null && int.tryParse(value) == null) {
              return 'Must be a valid number.';
            }
            if (isNumeric && value != null && int.parse(value) < 0) {
              return 'Cannot be negative.';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildDropdown(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final width = screenWidth > 600 ? screenWidth * 0.48 : double.infinity;

    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Section/Category',
            prefixIcon: Icon(Icons.category),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
            contentPadding: EdgeInsets.all(12),
          ),
          value: _selectedSection,
          hint: const Text('Select Category'),
          items: _sections.map((String section) {
            return DropdownMenuItem<String>(
              value: section,
              child: Text(section),
            );
          }).toList(),
          onChanged: _isLoading ? null : (String? newValue) {
            setState(() {
              _selectedSection = newValue;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select a section.';
            }
            return null;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.product == null;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header ---
            Text(
              isNew ? 'Add New Inventory Item' : 'Edit Product: ${_nameController.text}',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 30),

            // --- Form Content ---
            Form(
              key: _formKey,
              child: Wrap(
                spacing: 16.0, // Horizontal space between elements
                runSpacing: 0, // Vertical space between lines of elements
                children: [
                  _buildTextField(context, controller: _nameController, label: 'Product Name', icon: Icons.shopping_bag),
                  _buildTextField(context, controller: _idController, label: 'Product ID (SKU)', icon: Icons.vpn_key, isRequired: isNew), // Require ID on creation
                  _buildTextField(context, controller: _serialController, label: 'Serial/Batch Number', icon: Icons.numbers),
                  _buildTextField(context, controller: _uiaController, label: 'UIA Number', icon: Icons.pin),
                  _buildDropdown(context),
                  _buildTextField(context, controller: _locationController, label: 'Storage Location', icon: Icons.location_on),
                  _buildTextField(context, controller: _stockController, label: 'Current Stock Level', icon: Icons.layers, isNumeric: true),
                  _buildTextField(context, controller: _minAlertController, label: 'Min Stock Alert', icon: Icons.notifications, isNumeric: true),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // --- Action Buttons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _submitForm,
                  icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(isNew ? Icons.add : Icons.save),
                  label: Text(isNew ? 'Add Product' : 'Save Changes'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20), // Padding for keyboard
          ],
        ),
      ),
    );
  }
}