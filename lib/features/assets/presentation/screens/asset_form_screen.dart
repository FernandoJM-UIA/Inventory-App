import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';
import '../../../../core/services/scanner_service.dart';

class AssetFormScreen extends ConsumerStatefulWidget {
  final Asset? existingAsset;
  final String? initialUiaNumber;

  const AssetFormScreen({super.key, this.existingAsset, this.initialUiaNumber});

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> with SingleTickerProviderStateMixin {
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
  String? _selectedImagePath;

  final ImagePicker _picker = ImagePicker();

  final List<String> _units = ['Piece', 'Box', 'Unit', 'Set'];

  // Animation for Toast
  late AnimationController _toastController;
  late Animation<double> _toastAnimation;
  OverlayEntry? _toastEntry;

  @override
  void initState() {
    super.initState();
    final asset = widget.existingAsset;
    _nameController = TextEditingController(text: asset?.name ?? '');
    _serialController = TextEditingController(text: asset?.serialNumber ?? '');
    _uiaController = TextEditingController(text: asset?.uiaNumber ?? widget.initialUiaNumber ?? '');
    _notesController = TextEditingController(text: asset?.customNotes ?? '');
    _assignedUserController = TextEditingController(text: asset?.assignedUserId ?? '');
    
    _selectedSection = asset?.sectionId;
    _selectedLocation = asset?.locationId;
    _selectedUnit = asset?.unitOfMeasure;
    if (asset != null) {
      _selectedStatus = asset.status;
    }

    _toastController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _toastAnimation = CurvedAnimation(
      parent: _toastController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serialController.dispose();
    _uiaController.dispose();
    _notesController.dispose();
    _assignedUserController.dispose();
    _toastController.dispose();
    _removeToast();
    super.dispose();
  }

  void _showToast(String message, {bool isSuccess = true}) {
    _removeToast();
    setState(() {
      // Toast message updated via closure in OverlayEntry
    });

    _toastEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 40,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: ScaleTransition(
            scale: _toastAnimation,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSuccess ? Icons.check_circle : Icons.error,
                    color: isSuccess ? Colors.green : const Color(0xFFE53935),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_toastEntry!);
    _toastController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _toastController.reverse().then((_) => _removeToast());
      }
    });
  }

  void _removeToast() {
    _toastEntry?.remove();
    _toastEntry = null;
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  _getImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      _showToast('Failed to pick image: $e', isSuccess: false);
    }
  }



  Future<void> _scanUiaNumber() async {
    final code = await ScannerService().scanBarcode(context);
    if (code != null) {
      setState(() {
        _uiaController.text = code;
      });
    }
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) {
      _showToast("Please check the fields", isSuccess: false);
      return;
    }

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
      imageUrl: _selectedImagePath ?? widget.existingAsset?.imageUrl ?? '',
    );

    try {
      if (isEditing) {
        await controller.updateAsset(asset);
      } else {
        await controller.addAsset(asset);
      }

      if (mounted) {
        _showToast(isEditing ? 'Asset updated successfully' : 'Asset added successfully');
        await Future.delayed(const Duration(seconds: 1)); // Wait for toast
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showToast('Error: $e', isSuccess: false);
      }
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey[600]),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE53935), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assetControllerProvider);
    final sectionsState = ref.watch(masterDataControllerProvider(MasterDataType.section));
    final locationsState = ref.watch(masterDataControllerProvider(MasterDataType.building));

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.existingAsset != null ? "Edit Asset" : "Add Asset",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Image Upload Area
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey[300]!,
                          style: BorderStyle.solid,
                          width: 1,
                        ),
                        image: _selectedImagePath != null
                            ? DecorationImage(
                                image: FileImage(File(_selectedImagePath!)),
                                fit: BoxFit.cover,
                              )
                            : (widget.existingAsset?.imageUrl.isNotEmpty == true)
                                ? DecorationImage(
                                    image: NetworkImage(widget.existingAsset!.imageUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                      ),
                      child: (_selectedImagePath == null && (widget.existingAsset?.imageUrl.isEmpty ?? true))
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.05),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(Icons.camera_alt, size: 32, color: Color(0xFFE53935)),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Tap to upload image",
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Form Fields
                  TextFormField(
                    controller: _nameController,
                    decoration: _buildInputDecoration("Asset Name", Icons.inventory_2),
                    validator: (value) => value == null || value.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _serialController,
                          decoration: _buildInputDecoration("Serial Number", Icons.qr_code),
                          validator: (value) => value == null || value.isEmpty ? "Required" : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _uiaController,
                          decoration: _buildInputDecoration("UIA Number", Icons.barcode_reader).copyWith(
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.qr_code_scanner, color: Color(0xFFE53935)),
                              onPressed: _scanUiaNumber,
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty ? "Required" : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  InputDecorator(
                    decoration: _buildInputDecoration("Section", Icons.category),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedSection,
                        isDense: true,
                        isExpanded: true,
                        items: sectionsState is MasterDataLoaded
                            ? sectionsState.items.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList()
                            : [],
                        onChanged: (val) => setState(() => _selectedSection = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  InputDecorator(
                    decoration: _buildInputDecoration("Location", Icons.place),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedLocation,
                        isDense: true,
                        isExpanded: true,
                        items: locationsState is MasterDataLoaded
                            ? locationsState.items.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList()
                            : [],
                        onChanged: (val) => setState(() => _selectedLocation = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  InputDecorator(
                    decoration: _buildInputDecoration("Unit of Measure", Icons.straighten),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedUnit,
                        isDense: true,
                        isExpanded: true,
                        items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                        onChanged: (val) => setState(() => _selectedUnit = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  InputDecorator(
                    decoration: _buildInputDecoration("Status", Icons.info_outline),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<AssetStatus>(
                        value: _selectedStatus,
                        isDense: true,
                        isExpanded: true,
                        items: AssetStatus.values.map((s) => DropdownMenuItem(
                          value: s, 
                          child: Text(s.toString().split('.').last.toUpperCase()),
                        )).toList(),
                        onChanged: (val) => setState(() => _selectedStatus = val!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_selectedStatus == AssetStatus.assigned) ...[
                    TextFormField(
                      controller: _assignedUserController,
                      decoration: _buildInputDecoration("Assigned User ID", Icons.person),
                      validator: (value) => value == null || value.isEmpty ? "Required when assigned" : null,
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextFormField(
                    controller: _notesController,
                    decoration: _buildInputDecoration("Custom Notes", Icons.note),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveAsset,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: const Color(0xFFE53935).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        widget.existingAsset != null ? "Update Asset" : "Save Asset",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40), // Space for toast
                ],
              ),
            ),
    );
  }
}
