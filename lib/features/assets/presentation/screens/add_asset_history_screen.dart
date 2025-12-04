import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/asset_history_log.dart';
// import '../controllers/history_controller.dart'; // Removed unused import
import '../providers/asset_providers.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';

class AddAssetHistoryScreen extends ConsumerStatefulWidget {
  final String assetId;

  const AddAssetHistoryScreen({super.key, required this.assetId});

  @override
  ConsumerState<AddAssetHistoryScreen> createState() => _AddAssetHistoryScreenState();
}

class _AddAssetHistoryScreenState extends ConsumerState<AddAssetHistoryScreen> {
  final _formKey = GlobalKey<FormState>();
  AssetAction _selectedAction = AssetAction.maintenance;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitLog() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      final authState = ref.read(authControllerProvider);
      final userId = (authState is AuthAuthenticated) ? authState.user.id : 'UNKNOWN_USER';

      final newLog = AssetHistoryLog(
        id: const Uuid().v4(),
        assetId: widget.assetId,
        action: _selectedAction,
        performedByUserId: userId,
        timestamp: DateTime.now(),
        notes: _notesController.text,
      );

      await ref.read(historyControllerProvider.notifier).addLog(newLog);

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Log'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<AssetAction>(
                initialValue: _selectedAction, // Fixed deprecation
                decoration: const InputDecoration(
                  labelText: 'Action Type',
                  border: OutlineInputBorder(),
                ),
                items: AssetAction.values.map((action) {
                  return DropdownMenuItem(
                    value: action,
                    child: Text(action.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedAction = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter notes';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSubmitting ? null : _submitLog,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
