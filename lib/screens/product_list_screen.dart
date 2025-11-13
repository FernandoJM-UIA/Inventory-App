import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../state/app_state.dart';
import 'product_form_modal.dart';

// Change to StatefulWidget to manage search and filter state
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedSectionFilter;

  // Static list of unique sections for the filter dropdown
  final List<String> _sections = [
    'All Sections', 'Stationary', 'Audio/Video Equipment', 'Furniture',
    'IT Hardware', 'Consumables', 'Tools', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    // Listen for changes in the search field
    _searchController.addListener(_onSearchChanged);
    _selectedSectionFilter = _sections.first; // Default to 'All Sections'
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  // --- Filter and Search Logic ---
  List<Product> _filterProducts(List<Product> products) {
    List<Product> filteredProducts = products;

    // 1. Apply Section Filter
    if (_selectedSectionFilter != null && _selectedSectionFilter != 'All Sections') {
      filteredProducts = filteredProducts
          .where((p) => p.section == _selectedSectionFilter)
          .toList();
    }

    // 2. Apply Search Query
    if (_searchQuery.isNotEmpty) {
      filteredProducts = filteredProducts.where((p) {
        return p.name.toLowerCase().contains(_searchQuery) ||
            p.productId.toLowerCase().contains(_searchQuery) ||
            p.serialNumber.toLowerCase().contains(_searchQuery) ||
            p.location.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return filteredProducts;
  }

  // Helper to open the Add/Edit form modal
  void _openProductForm({Product? product}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: isMobile ? 50 : 100),
        child: ProductFormModal(product: product),
      ),
    );
  }

  // --- Delete Logic ---
  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete "${product.name}"? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
              child: const Text('Delete'),
              onPressed: () async {
                final collectionRef = db.collection('artifacts').doc(appId).collection('public').doc('data').collection('products');
                try {
                  await collectionRef.doc(product.id).delete();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${product.name} deleted successfully.')),
                  );
                } catch (e) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Deletion failed: $e'), backgroundColor: Theme.of(context).colorScheme.error),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    // Firestore query to fetch ALL products (filtering happens client-side)
    final productsStream = db
        .collection('artifacts')
        .doc(appId)
        .collection('public')
        .doc('data')
        .collection('products')
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: productsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Theme.of(context).colorScheme.error)));
        }

        final allProducts = snapshot.data!.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList();

        // Apply search and filter logic to the fetched list
        final filteredProducts = _filterProducts(allProducts);

        if (allProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('No inventory items found.', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 20),
                FloatingActionButton.extended(
                  onPressed: () => _openProductForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add First Product'),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header and Add Button ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Inventory Articles (${filteredProducts.length})',
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  FloatingActionButton.extended(
                    onPressed: () => _openProductForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Product'),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // --- Search and Filter Bar ---
              Wrap(
                spacing: 16.0,
                runSpacing: 10.0,
                alignment: WrapAlignment.start,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 300,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search by Name, ID, or Location',
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 200,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Filter by Section',
                        prefixIcon: Icon(Icons.filter_list),
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                        contentPadding: EdgeInsets.all(12),
                      ),
                      value: _selectedSectionFilter,
                      items: _sections.map((String section) {
                        return DropdownMenuItem<String>(
                          value: section,
                          child: Text(section),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedSectionFilter = newValue;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Expanded(
                child: filteredProducts.isEmpty && allProducts.isNotEmpty
                    ? Center(
                  child: Text(
                    'No results found for current search/filter criteria.',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                )
                    : isMobile
                    ? _buildMobileList(context, filteredProducts)
                    : _buildDesktopTable(context, filteredProducts),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Mobile List View ---
  Widget _buildMobileList(BuildContext context, List<Product> products) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final isLowStock = product.currentStock <= product.minStockAlert;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: isLowStock ? Theme.of(context).colorScheme.errorContainer : Theme.of(context).colorScheme.surface,
          child: ListTile(
            leading: Icon(
              Icons.inventory_2,
              color: isLowStock ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
            ),
            title: Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ID: ${product.productId} | Section: ${product.section}'),
                Text('Location: ${product.location}'),
                if (isLowStock)
                  Text(
                    'LOW STOCK: ${product.currentStock} units left!',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.error),
                  ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${product.currentStock}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(product.unitOfMeasure, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            onTap: () => _openProductForm(product: product),
          ),
        );
      },
    );
  }

  // --- Desktop/Tablet Table View ---
  Widget _buildDesktopTable(BuildContext context, List<Product> products) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Card(
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Product ID', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Section', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Location', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Stock', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: products.map((product) {
            final isLowStock = product.currentStock <= product.minStockAlert;

            return DataRow(
              cells: [
                DataCell(Text(product.productId)),
                DataCell(Text(product.name)),
                DataCell(Text(product.section)),
                DataCell(Text(product.location)),
                DataCell(Text('${product.currentStock} ${product.unitOfMeasure}')),
                DataCell(
                  isLowStock
                      ? Row(
                    children: [
                      Icon(Icons.warning, color: Theme.of(context).colorScheme.error, size: 18),
                      const SizedBox(width: 4),
                      Text('Low', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                  )
                      : Text('OK', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _openProductForm(product: product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.grey),
                        onPressed: () => _deleteProduct(product),
                      ),
                    ],
                  ),
                ),
              ],
              color: isLowStock ? MaterialStateProperty.all<Color>(Theme.of(context).colorScheme.errorContainer) : null,
            );
          }).toList(),
        ),
      ),
    );
  }
}