import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../state/app_state.dart';

// Enum to define the type of transaction
enum TransactionType { stockIn, stockOut }

class TransactionScreenContent extends StatefulWidget {
  const TransactionScreenContent({super.key});

  @override
  State<TransactionScreenContent> createState() => _TransactionScreenContentState();
}

class _TransactionScreenContentState extends State<TransactionScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  Product? _selectedProduct;
  TransactionType _transactionType = TransactionType.stockIn;
  bool _isLoading = false;
  List<Product> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  // --- Search Logic ---
  void _onSearchChanged() {
    setState(() {
      _selectedProduct = null;
      _searchResults = [];
    });
    if (_searchController.text.isNotEmpty) {
      _performSearch(_searchController.text);
    }
  }

  Future<void> _performSearch(String query) async {
    // Only search if query is long enough
    if (query.length < 3) return;

    final queryLower = query.toLowerCase();

    // Query Firestore for matching products by name or ID
    final collectionRef = db.collection('artifacts').doc(appId).collection('public').doc('data').collection('products');

    try {
      // NOTE: Firestore queries are limited to simple searches.
      // We will perform a basic search and filter in memory for simplicity.
      // For a massive inventory, you would use Algolia or a custom backend search service.
      final snapshot = await collectionRef.limit(50).get();

      final results = snapshot.docs.map((doc) => Product.fromFirestore(doc)).where((product) {
        return product.name.toLowerCase().contains(queryLower) ||
            product.productId.toLowerCase().contains(queryLower) ||
            product.serialNumber.toLowerCase().contains(queryLower);
      }).toList();

      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      _showSnackbar('Search failed: $e', isError: true);
    }
  }

  void _selectProduct(Product product) {
    setState(() {
      _selectedProduct = product;
      _searchController.text = product.name;
      _searchResults = [];
    });
  }

  // --- Transaction Logic (Update Stock) ---
  Future<void> _commitTransaction() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null) {
      _showSnackbar('Please select a product and enter a valid quantity.', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final quantityChange = int.tryParse(_quantityController.text) ?? 0;
    if (quantityChange <= 0) {
      _showSnackbar('Quantity must be greater than zero.', isError: true);
      setState(() { _isLoading = false; });
      return;
    }

    // Determine the new stock level
    int newStock = _selectedProduct!.currentStock;
    if (_transactionType == TransactionType.stockIn) {
      newStock += quantityChange;
    } else {
      newStock -= quantityChange;
      // Check for stockout prevention
      if (newStock < 0) {
        _showSnackbar('Cannot remove $quantityChange units. Only ${_selectedProduct!.currentStock} in stock.', isError: true);
        setState(() { _isLoading = false; });
        return;
      }
    }

    final collectionRef = db.collection('artifacts').doc(appId).collection('public').doc('data').collection('products');

    try {
      await collectionRef.doc(_selectedProduct!.id).update({
        'current_stock': newStock,
        'last_updated': FieldValue.serverTimestamp(),
      });

      // Clear form and show success
      _resetForm(
        successMessage: '${_selectedProduct!.name} stock updated successfully! New stock: $newStock.',
      );

    } catch (e) {
      _showSnackbar('Transaction failed: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- UI Helpers ---

  void _resetForm({String? successMessage}) {
    setState(() {
      _selectedProduct = null;
      _quantityController.clear();
      _searchController.clear();
      _searchResults = [];
      _transactionType = TransactionType.stockIn; // Reset to default
    });
    if (successMessage != null) {
      _showSnackbar(successMessage);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Widget _buildProductDetailsCard(BuildContext context) {
    if (_selectedProduct == null) return const SizedBox.shrink();

    final product = _selectedProduct!;
    final isLowStock = product.currentStock <= product.minStockAlert;

    return Card(
      color: Theme.of(context).colorScheme.tertiary,
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            _detailRow(Icons.pin, 'ID:', product.productId),
            _detailRow(Icons.location_on, 'Location:', product.location),
            _detailRow(Icons.category, 'Section:', product.section),

            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.layers, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text('Current Stock:', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text(
                  '${product.currentStock} ${product.unitOfMeasure}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isLowStock ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            if (isLowStock)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Alert: Below minimum stock (${product.minStockAlert})!', style: TextStyle(color: Theme.of(context).colorScheme.error, fontStyle: FontStyle.italic)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // --- Barcode Scanner Placeholder ---
  Widget _buildBarcodeScanner(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 16),
      elevation: 2,
      child: ListTile(
        leading: Icon(Icons.qr_code_scanner, color: Theme.of(context).colorScheme.primary),
        title: const Text('Use Barcode/QR Scanner (Mobile)'),
        subtitle: const Text('Scan product ID to load details instantly.'),
        trailing: FilledButton.icon(
          onPressed: () {
            _showSnackbar('Barcode Scanner Placeholder triggered. Scanning logic would go here!');
            // Simulate selecting a product instantly after scan
            // For demo: load the Ergonomic Office Chair instantly
            _performSearch('PRD-723').then((_) {
              if (_searchResults.isNotEmpty) {
                _selectProduct(_searchResults.first);
              }
            });
          },
          icon: const Icon(Icons.camera_alt),
          label: const Text('Scan'),
        ),
      ),
    );
  }

  // --- Main Build Method ---
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock Transactions',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 30),

            _buildBarcodeScanner(context),

            // --- Product Search ---
            const Text('1. Find Product', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Product Name, ID, or Serial Number',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged();
                  },
                )
                    : null,
              ),
            ),

            // --- Search Results Dropdown ---
            if (_searchResults.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                margin: const EdgeInsets.only(top: 8),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final product = _searchResults[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text('ID: ${product.productId} | Stock: ${product.currentStock}'),
                      onTap: () => _selectProduct(product),
                    );
                  },
                ),
              ),

            // --- Product Details ---
            _buildProductDetailsCard(context),

            if (_selectedProduct != null) ...[
              const SizedBox(height: 30),

              // --- Transaction Form ---
              const Text('2. Record Movement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Transaction Type Selector ---
                    ToggleButtons(
                      isSelected: [
                        _transactionType == TransactionType.stockIn,
                        _transactionType == TransactionType.stockOut,
                      ],
                      onPressed: (int index) {
                        setState(() {
                          _transactionType = index == 0 ? TransactionType.stockIn : TransactionType.stockOut;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      selectedColor: Theme.of(context).colorScheme.onPrimary,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                      fillColor: _transactionType == TransactionType.stockIn
                          ? Colors.green.shade700 // Green for Stock In
                          : Theme.of(context).colorScheme.error, // Red for Stock Out
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text('STOCK IN (Receipt)', style: TextStyle(color: _transactionType == TransactionType.stockIn ? Theme.of(context).colorScheme.onPrimary : null)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text('STOCK OUT (Issue)', style: TextStyle(color: _transactionType == TransactionType.stockOut ? Theme.of(context).colorScheme.onPrimary : null)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // --- Quantity Input ---
                    TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Quantity to ${_transactionType == TransactionType.stockIn ? 'Add' : 'Remove'}',
                        hintText: 'e.g., 5',
                        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                        prefixIcon: const Icon(Icons.numbers),
                      ),
                      validator: (value) {
                        if (value == null || int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Enter a valid quantity greater than 0.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // --- Commit Button ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: _isLoading ? null : _commitTransaction,
                        icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check_circle),
                        label: Text(
                          _isLoading
                              ? 'Processing...'
                              : 'Commit Stock ${_transactionType == TransactionType.stockIn ? 'In' : 'Out'}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _transactionType == TransactionType.stockIn
                              ? Colors.green.shade700
                              : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
