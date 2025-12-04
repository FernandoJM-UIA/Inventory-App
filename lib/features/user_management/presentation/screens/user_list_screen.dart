import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/export_service.dart';
import '../../../../features/auth/domain/entities/user.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../controllers/user_controller.dart';
import '../providers/user_providers.dart';

import 'user_form_screen.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  final _searchController = TextEditingController();
  String? _selectedDepartmentId;
  bool _isCardView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userControllerProvider.notifier).loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref.read(userControllerProvider.notifier).loadUsers(
          searchQuery: value,
          departmentId: _selectedDepartmentId,
        );
  }

  void _onDepartmentChanged(String? value) {
    setState(() {
      _selectedDepartmentId = value;
    });
    ref.read(userControllerProvider.notifier).loadUsers(
          searchQuery: _searchController.text,
          departmentId: value,
        );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Users'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Consumer(
              builder: (context, ref, child) {
                final departmentsState = ref.watch(masterDataControllerProvider(MasterDataType.department));
                return InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDepartmentId,
                      isDense: true,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All Departments')),
                        if (departmentsState is MasterDataLoaded)
                          ...departmentsState.items.map(
                            (dept) => DropdownMenuItem(value: dept.id, child: Text(dept.name)),
                          ),
                      ],
                      onChanged: (val) {
                        _onDepartmentChanged(val);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _onDepartmentChanged(null);
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userControllerProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Users', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          // Header Controls
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: _showFilterDialog,
                      color: _selectedDepartmentId != null ? const Color(0xFFE53935) : Colors.grey,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 12),
                // View Toggle & Export
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(2),
                      child: Row(
                        children: [
                          _ViewToggleButton(
                            icon: Icons.grid_view,
                            isSelected: _isCardView,
                            onTap: () => setState(() => _isCardView = true),
                          ),
                          _ViewToggleButton(
                            icon: Icons.table_rows,
                            isSelected: !_isCardView,
                            onTap: () => setState(() => _isCardView = false),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Export Users'),
                            content: const Text('Choose export format:'),
                            actions: [
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final users = (userState is UserLoaded) ? userState.users : <User>[];
                                  if (users.isNotEmpty) {
                                    await ExportService().exportUsersToCsv(users);
                                  }
                                },
                                child: const Text('CSV'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final users = (userState is UserLoaded) ? userState.users : <User>[];
                                  if (users.isNotEmpty) {
                                    await ExportService().exportUsersToPdf(users);
                                  }
                                },
                                child: const Text('PDF'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded),
                      tooltip: 'Export',
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: Builder(
              builder: (context) {
                if (userState is UserLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (userState is UserError) {
                  return Center(child: Text('Error: ${userState.message}'));
                } else if (userState is UserLoaded) {
                  if (userState.users.isEmpty) {
                    return const Center(child: Text('No users found.'));
                  }
                  return _isCardView
                      ? _buildCardView(userState.users)
                      : _buildTableView(userState.users);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const UserFormScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFFE53935),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCardView(List<User> users) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _UserCard(
          user: user,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserFormScreen(user: user),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTableView(List<User> users) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Status')),
          ],
          rows: users.map((user) {
            return DataRow(
              onSelectChanged: (_) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserFormScreen(user: user),
                  ),
                );
              },
              cells: [
                DataCell(Text('${user.firstName} ${user.lastName}')),
                DataCell(Text(user.role.toString().split('.').last.toUpperCase())),
                DataCell(Text(user.email)),
                DataCell(_StatusBadge(isActive: user.isActive, isSmall: true)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ViewToggleButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? const Color(0xFFE53935) : Colors.grey,
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;
  final VoidCallback onTap;

  const _UserCard({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: user.photoUrl != null
                      ? (user.photoUrl!.startsWith('http')
                          ? NetworkImage(user.photoUrl!)
                          : FileImage(File(user.photoUrl!)) as ImageProvider)
                      : null,
                  child: user.photoUrl == null
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${user.firstName} ${user.lastName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.role.toString().split('.').last.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status
                _StatusBadge(isActive: user.isActive),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  final bool isSmall;

  const _StatusBadge({required this.isActive, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.green : Colors.grey;
    final text = isActive ? 'ACTIVE' : 'INACTIVE';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 8, vertical: isSmall ? 2 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: isSmall ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
