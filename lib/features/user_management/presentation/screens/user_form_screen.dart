import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:inventory_ibero/features/auth/domain/entities/user.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../controllers/user_controller.dart';
import '../providers/user_providers.dart';

class UserFormScreen extends ConsumerStatefulWidget {
  final User? user;

  const UserFormScreen({super.key, this.user});

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  
  UserRole _selectedRole = UserRole.employee;
  String? _selectedDepartment;
  String? _selectedBuilding;
  String? _selectedLevel;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _firstNameController = TextEditingController(text: user?.firstName ?? '');
    _lastNameController = TextEditingController(text: user?.lastName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    
    if (user != null) {
      _selectedRole = user.role;
      _selectedDepartment = user.departmentId;
      _selectedBuilding = user.buildingId;
      _selectedLevel = user.levelId;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final isEditing = widget.user != null;
      final user = User(
        id: isEditing ? widget.user!.id : const Uuid().v4(),
        email: _emailController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        role: _selectedRole,
        departmentId: _selectedDepartment,
        buildingId: _selectedBuilding,
        levelId: _selectedLevel,
        isActive: widget.user?.isActive ?? true,
      );

      try {
        if (isEditing) {
          await ref.read(userControllerProvider.notifier).updateUser(user);
        } else {
          await ref.read(userControllerProvider.notifier).createUser(user);
        }
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final departments = ref.watch(masterDataControllerProvider(MasterDataType.department));
    final buildings = ref.watch(masterDataControllerProvider(MasterDataType.building));
    final levels = ref.watch(masterDataControllerProvider(MasterDataType.level));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user != null ? 'Edit User' : 'New User'),
        actions: [
          if (widget.user != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Deactivate User?'),
                    content: const Text('This user will be soft deleted.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Deactivate', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(userControllerProvider.notifier).deleteUser(widget.user!.id);
                  if (mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Identity
            Text('Identity', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(labelText: 'First Name', border: OutlineInputBorder()),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(labelText: 'Last Name', border: OutlineInputBorder()),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 24),

            // Role & Organization
            Text('Organization', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<UserRole>(
              value: _selectedRole,
              decoration: const InputDecoration(labelText: 'Role', border: OutlineInputBorder()),
              items: UserRole.values.map((role) {
                return DropdownMenuItem(
                  value: role,
                  child: Text(role.toString().split('.').last.toUpperCase()),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDepartment,
              decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder()),
              items: departments is MasterDataLoaded
                  ? departments.items.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList()
                  : [],
              onChanged: (val) => setState(() => _selectedDepartment = val),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedBuilding,
              decoration: const InputDecoration(labelText: 'Building', border: OutlineInputBorder()),
              items: buildings is MasterDataLoaded
                  ? buildings.items.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList()
                  : [],
              onChanged: (val) => setState(() => _selectedBuilding = val),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedLevel,
              decoration: const InputDecoration(labelText: 'Level', border: OutlineInputBorder()),
              items: levels is MasterDataLoaded
                  ? levels.items.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList()
                  : [],
              onChanged: (val) => setState(() => _selectedLevel = val),
            ),
            const SizedBox(height: 32),
            
            FilledButton(
              onPressed: _submit,
              child: Text(widget.user != null ? 'Update User' : 'Create User'),
            ),
          ],
        ),
      ),
    );
  }
}
