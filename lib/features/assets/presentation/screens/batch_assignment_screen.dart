import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:inventory_ibero/features/auth/domain/entities/user.dart';
import 'package:inventory_ibero/features/user_management/presentation/controllers/user_controller.dart';
import 'package:inventory_ibero/features/user_management/presentation/providers/user_providers.dart';
import '../../domain/entities/asset.dart';
import '../../domain/entities/asset_history_log.dart';
import '../controllers/asset_controller.dart';
import '../controllers/history_controller.dart';
import '../providers/asset_providers.dart';

class BatchAssignmentScreen extends ConsumerStatefulWidget {
  const BatchAssignmentScreen({super.key});

  @override
  ConsumerState<BatchAssignmentScreen> createState() => _BatchAssignmentScreenState();
}

class _BatchAssignmentScreenState extends ConsumerState<BatchAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final Set<String> _selectedAssetIds = {};
  String? _selectedUserId;
  DateTime? _deadlineDate;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userControllerProvider.notifier).loadUsers();
      ref.read(assetControllerProvider.notifier).loadAssets();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _deadlineDate) {
      setState(() {
        _deadlineDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAssetIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one asset')),
      );
      return;
    }
    if (_selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a user')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final assetState = ref.read(assetControllerProvider);
      final historyNotifier = ref.read(historyControllerProvider.notifier);
      final assetNotifier = ref.read(assetControllerProvider.notifier);

      if (assetState is AssetLoaded) {
        final selectedAssets = assetState.assets.where((a) => _selectedAssetIds.contains(a.id));

        for (final asset in selectedAssets) {
          final updatedAsset = Asset(
            id: asset.id,
            name: asset.name,
            serialNumber: asset.serialNumber,
            uiaNumber: asset.uiaNumber,
            sectionId: asset.sectionId,
            locationId: asset.locationId,
            unitOfMeasureId: asset.unitOfMeasureId,
            status: AssetStatus.assigned,
            assignedUserId: _selectedUserId,
            assignedDate: DateTime.now(),
            deadlineDate: _deadlineDate,
            imageUrl: asset.imageUrl,
            createdAt: asset.createdAt,
            customNotes: asset.customNotes,
          );

          await assetNotifier.updateAsset(updatedAsset);

          final log = AssetHistoryLog(
            id: const Uuid().v4(),
            assetId: asset.id,
            action: AssetAction.assigned,
            performedByUserId: 'CURRENT-USER-ID', 
            targetUserId: _selectedUserId,
            timestamp: DateTime.now(),
            notes: _notesController.text.isNotEmpty
                ? 'Batch Assignment: ${_notesController.text}'
                : 'Batch Assignment',
          );
          await historyNotifier.addLog(log);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Batch assignment complete')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetState = ref.watch(assetControllerProvider);
    final userState = ref.watch(userControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Assignment'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Assignment Details', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      if (userState is UserLoaded)
                        DropdownButtonFormField<String>(
                          value: _selectedUserId,
                          decoration: const InputDecoration(
                            labelText: 'Assign To User',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
                          ),
                          items: userState.users.map((u) {
                            return DropdownMenuItem(
                              value: u.id,
                              child: Text('${u.firstName} ${u.lastName}'),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedUserId = val),
                          validator: (val) => val == null ? 'Required' : null,
                        )
                      else if (userState is UserLoading)
                        const Center(child: CircularProgressIndicator())
                      else
                        const Text('Error loading users'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectDate(context),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Deadline Date',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text(
                                  _deadlineDate != null
                                      ? '${_deadlineDate!.day}/${_deadlineDate!.month}/${_deadlineDate!.year}'
                                      : 'Select Date',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.note),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Available Assets (${_selectedAssetIds.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (assetState is AssetLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (assetState is AssetLoaded) {
                    final availableAssets = assetState.assets
                        .where((a) => a.status == AssetStatus.available)
                        .toList();

                    if (availableAssets.isEmpty) {
                      return const Center(child: Text('No available assets found.'));
                    }

                    return ListView.builder(
                      itemCount: availableAssets.length,
                      itemBuilder: (context, index) {
                        final asset = availableAssets[index];
                        final isSelected = _selectedAssetIds.contains(asset.id);
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                _selectedAssetIds.add(asset.id);
                              } else {
                                _selectedAssetIds.remove(asset.id);
                              }
                            });
                          },
                          title: Text(asset.name),
                          subtitle: Text(asset.uiaNumber),
                          secondary: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              asset.imageUrl,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text('Assign ${_selectedAssetIds.length} Assets'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
