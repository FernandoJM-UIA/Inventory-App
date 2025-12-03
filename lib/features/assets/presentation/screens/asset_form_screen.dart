import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';

class AssetFormScreen extends ConsumerStatefulWidget {
  final Asset? existingAsset;

  const AssetFormScreen({super.key, this.existingAsset});

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _serialController;
  late TextEditingController _uiaController;
  late TextEditingController _notesController;
  late TextEditingController _assignedUserController;
  
  String? _selectedSection;
  String? _selectedLocation;
  String? _selectedUnit;
  AssetStatus _selectedStatus = AssetStatus.available;

  final List<String> _units = ['Piece', 'Box', 'Unit', 'Set'];

  @override
  void initState() {
    super.initState();
    final asset = widget.existingAsset;
    _nameController = TextEditingController(text: asset?.name ?? '');
    _serialController = TextEditingController(text: asset?.serialNumber ?? '');
    _uiaController = TextEditingController(text: asset?.uiaNumber ?? '');
    _notesController = TextEditingController(text: asset?.customNotes ?? '');
    _assignedUserController = TextEditingController(text: asset?.assignedUserId ?? '');
    
    _selectedSection = asset?.sectionId;
    _selectedLocation = asset?.locationId;
    _selectedUnit = asset?.unitOfMeasure;
    if (asset != null) {
      _selectedStatus = asset.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serialController.dispose();
    _uiaController.dispose();
    _notesController.dispose();
    _assignedUserController.dispose();
    super.dispose();
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(assetControllerProvider.notifier);
    final isEditing = widget.existingAsset != null;

    final asset = Asset(
      id: widget.existingAsset?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      serialNumber: _serialController.text.trim(),
      uiaNumber: _uiaController.text.trim(),
      sectionId: _selectedSection!,
      locationId: _selectedLocation!,
      unitOfMeasureId: _selectedUnit!,
      status: _selectedStatus,
      customNotes: _notesController.text.trim(),
      createdAt: widget.existingAsset?.createdAt ?? DateTime.now(),
      assignedUserId: _assignedUserController.text.trim().isEmpty ? null : _assignedUserController.text.trim(),
      assignedDate: widget.existingAsset?.assignedDate ?? (_selectedStatus == AssetStatus.assigned ? DateTime.now() : null),
      imageUrl: widget.existingAsset?.imageUrl ?? 'https://placehold.co/600x400/png',
    );

    try {
      if (isEditing) {
        await controller.updateAsset(asset);
      } else {
        await controller.addAsset(asset);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Asset updated' : 'Asset added'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assetControllerProvider);
    final sectionsState = ref.watch(masterDataControllerProvider(MasterDataType.section));
    final locationsState = ref.watch(masterDataControllerProvider(MasterDataType.building));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingAsset != null ? "Edit Asset" : "New Asset"),
        actions: [
          if (widget.existingAsset != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Asset?'),
                    content: const Text('This asset will be marked as written off.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(assetControllerProvider.notifier).deleteAsset(widget.existingAsset!.id);
                  if (mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // Basic Info
                  Text("Basic Information",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Asset Name",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.inventory_2),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // Identification
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _serialController,
                          decoration: const InputDecoration(
                            labelText: "Serial Number",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.qr_code),
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? "Required" : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _uiaController,
                          decoration: const InputDecoration(
                            labelText: "UIA Number",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.barcode_reader),
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? "Required" : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Categorization
                  Text("Categorization",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 16),
                  
                  // Sections Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSection,
                    decoration: const InputDecoration(
                      labelText: "Section",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: sectionsState is MasterDataLoaded
                        ? sectionsState.items.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList()
                        : [],
                    onChanged: (val) => setState(() => _selectedSection = val),
                    validator: (val) => val == null ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // Locations Dropdown (Buildings)
                  DropdownButtonFormField<String>(
                    initialValue: _selectedLocation,
                    decoration: const InputDecoration(
                      labelText: "Location (Building)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.place),
                    ),
                    items: locationsState is MasterDataLoaded
                        ? locationsState.items.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList()
                        : [],
                    onChanged: (val) => setState(() => _selectedLocation = val),
                    validator: (val) => val == null ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  
                  DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: "Unit of Measure",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.straighten),
                    ),
                    items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (val) => setState(() => _selectedUnit = val),
                    validator: (val) => val == null ? "Required" : null,
                  ),
                  const SizedBox(height: 24),

                  // Status & Meta
                  Text("Status & Notes",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<AssetStatus>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: "Status",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.info_outline),
                    ),
                    items: AssetStatus.values.map((s) => DropdownMenuItem(
                      value: s, 
                      child: Text(s.name.toUpperCase()),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val!),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedStatus == AssetStatus.assigned) ...[
                    TextFormField(
                      controller: _assignedUserController,
                      decoration: const InputDecoration(
                        labelText: "Assigned User ID",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? "Required when assigned" : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: "Custom Notes",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.note),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: _saveAsset,
                      child: Text(widget.existingAsset != null ? "Update Asset" : "Create Asset"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
