import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';
import '../controllers/asset_controller.dart';
import 'asset_history_list_screen.dart';
import 'asset_form_screen.dart';
import '../widgets/asset_action_dialog.dart';

import '../../../../core/services/export_service.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/auth/domain/entities/user.dart';

class AssetListScreen extends ConsumerStatefulWidget {
  final String? initialSearchQuery;

  const AssetListScreen({super.key, this.initialSearchQuery});

  @override
  ConsumerState<AssetListScreen> createState() => _AssetListScreenState();
}

class _AssetListScreenState extends ConsumerState<AssetListScreen> {
  AssetStatus? _selectedStatus;
  String? _selectedLocationId;
  bool _isCardView = true;
  bool _isSortAscending = false;

  final TextEditingController _searchController = TextEditingController();
  
  // Bulk Selection
  bool _isSelectionMode = false;
  final Set<String> _selectedAssetIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialSearchQuery != null) {
      _searchController.text = widget.initialSearchQuery!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(assetControllerProvider.notifier).loadAssets(
        searchQuery: widget.initialSearchQuery,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    ref.read(assetControllerProvider.notifier).loadAssets(
          status: _selectedStatus,
          locationId: _selectedLocationId,
          searchQuery: _searchController.text,
        );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Assets'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<AssetStatus>(
                  value: _selectedStatus,
                  isDense: true,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...AssetStatus.values.map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.toString().split('.').last.toUpperCase()),
                        )),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedStatus = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Consumer(
              builder: (context, ref, child) {
                final locationsState = ref.watch(masterDataControllerProvider(MasterDataType.building));
                return InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedLocationId,
                      isDense: true,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All')),
                        if (locationsState is MasterDataLoaded)
                          ...locationsState.items.map((l) => DropdownMenuItem(
                                value: l.id,
                                child: Text(l.name),
                              )),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedLocationId = val);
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
              setState(() {
                _selectedStatus = null;
                _selectedLocationId = null;
              });
              _onFilterChanged();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              _onFilterChanged();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetState = ref.watch(assetControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final isGuest = authState is AuthAuthenticated && authState.user.role == UserRole.guest;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: _isSelectionMode 
            ? Text('${_selectedAssetIds.length} Selected')
            : const Text('Assets', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _isSelectionMode = false;
                    _selectedAssetIds.clear();
                  });
                },
              )
            : null,
        actions: [
          if (_isSelectionMode && !isGuest)
            IconButton(
              icon: const Icon(Icons.delete, color: Color(0xFFE53935)),
              onPressed: () {
                _showBulkDeleteConfirmation(context);
              },
            ),
        ],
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
                    hintText: 'Search assets...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: _showFilterDialog,
                      color: (_selectedStatus != null || _selectedLocationId != null)
                          ? const Color(0xFFE53935)
                          : Colors.grey,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (val) {
                    _onFilterChanged();
                  },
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
                            title: const Text('Export Assets'),
                            content: const Text('Choose export format:'),
                            actions: [
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final assets = (assetState is AssetLoaded) ? assetState.assets : <Asset>[];
                                  if (assets.isNotEmpty) {
                                    await ExportService().exportAssetsToCsv(assets);
                                  }
                                },
                                child: const Text('CSV'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final assets = (assetState is AssetLoaded) ? assetState.assets : <Asset>[];
                                  if (assets.isNotEmpty) {
                                    await ExportService().exportAssetsToPdf(assets);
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
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _isSortAscending = !_isSortAscending;
                        });
                        ref.read(assetControllerProvider.notifier).sortAssets(_isSortAscending);
                      },
                      icon: Icon(_isSortAscending ? Icons.arrow_upward : Icons.arrow_downward),
                      tooltip: _isSortAscending ? 'Sort Oldest First' : 'Sort Newest First',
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
                if (assetState is AssetLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (assetState is AssetError) {
                  return Center(child: Text('Error: ${assetState.message}'));
                } else if (assetState is AssetLoaded) {
                  if (assetState.assets.isEmpty) {
                    return const Center(child: Text('No assets found.'));
                  }
                  return _isCardView
                      ? _buildCardView(assetState.assets, isGuest)
                      : _buildTableView(assetState.assets, isGuest);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isGuest
          ? null
          : FloatingActionButton(
              heroTag: 'asset_list_fab',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AssetFormScreen(),
                  ),
                );
              },
              backgroundColor: const Color(0xFFE53935),
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }

  Widget _buildCardView(List<Asset> assets, bool isGuest) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assets.length,
      itemBuilder: (context, index) {
        final asset = assets[index];
        return _AssetCard(
          asset: asset,
          isGuest: isGuest,
          isSelected: _selectedAssetIds.contains(asset.id),
          isSelectionMode: _isSelectionMode,
          onLongPress: isGuest ? null : () {
            setState(() {
              _isSelectionMode = true;
              _selectedAssetIds.add(asset.id);
            });
          },
          onSelect: (val) {
             setState(() {
                if (val == true) {
                  _selectedAssetIds.add(asset.id);
                } else {
                  _selectedAssetIds.remove(asset.id);
                  if (_selectedAssetIds.isEmpty) {
                    _isSelectionMode = false;
                  }
                }
             });
          },
          onEdit: () {
             Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AssetFormScreen(existingAsset: asset),
              ),
            );
          },
          onDelete: () {
            _showDeleteConfirmation(context, asset);
          },
          onUpdateStatus: () {
            showDialog(
              context: context,
              builder: (_) => AssetActionDialog(asset: asset),
            );
          },
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AssetHistoryListScreen(asset: asset),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTableView(List<Asset> assets, bool isGuest) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('UIA')),
            DataColumn(label: Text('Status')),
            if (!isGuest) const DataColumn(label: Text('Actions')),
          ],
          rows: assets.map((asset) {
            return DataRow(
              onSelectChanged: (_) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AssetHistoryListScreen(asset: asset),
                  ),
                );
              },
              cells: [
                DataCell(Text(asset.name)),
                DataCell(Text(asset.uiaNumber)),
                DataCell(_StatusBadge(status: asset.status, isSmall: true)),
                if (!isGuest)
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                          onPressed: () {
                             Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssetFormScreen(existingAsset: asset),
                              ),
                            );
                          },
                        ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                            onPressed: () {
                               _showDeleteConfirmation(context, asset);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.published_with_changes, size: 20, color: Colors.orange),
                            tooltip: 'Update Status',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => AssetActionDialog(asset: asset),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
  void _showDeleteConfirmation(BuildContext context, Asset asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Asset'),
        content: Text('Are you sure you want to delete "${asset.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(assetControllerProvider.notifier).deleteAsset(asset.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showBulkDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Assets'),
        content: Text('Are you sure you want to delete ${_selectedAssetIds.length} assets?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Implement bulk delete in controller or loop
              // For now, loop
              for (final id in _selectedAssetIds) {
                ref.read(assetControllerProvider.notifier).deleteAsset(id);
              }
              setState(() {
                _selectedAssetIds.clear();
                _isSelectionMode = false;
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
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

class _AssetCard extends StatelessWidget {
  final Asset asset;
  final VoidCallback onTap;
  final bool isGuest;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onLongPress;
  final ValueChanged<bool?>? onSelect;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onUpdateStatus;

  const _AssetCard({
    required this.asset,
    required this.onTap,
    this.isGuest = false,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onLongPress,
    this.onSelect,
    this.onEdit,
    this.onDelete,
    this.onUpdateStatus,
  });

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
          onTap: isSelectionMode ? () => onSelect?.call(!isSelected) : onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                if (isSelectionMode)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Checkbox(
                      value: isSelected,
                      onChanged: onSelect,
                      activeColor: const Color(0xFFE53935),
                    ),
                  ),
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[100],
                    child: asset.imageUrl.isNotEmpty
                        ? (asset.imageUrl.startsWith('http')
                            ? Image.network(
                                asset.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: Colors.grey),
                              )
                            : Image.file(
                                File(asset.imageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: Colors.grey),
                              ))
                        : const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        asset.uiaNumber,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(asset.createdAt),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StatusBadge(status: asset.status),
                    if (!isGuest && !isSelectionMode) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: onEdit,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.edit, size: 18, color: Colors.blue),
                            ),
                          ),
                          InkWell(
                            onTap: onDelete,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.delete, size: 18, color: Colors.red),
                            ),
                          ),
                          InkWell(
                            onTap: onUpdateStatus,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.published_with_changes, size: 18, color: Colors.orange),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final aDate = DateTime(date.year, date.month, date.day);

    if (aDate == today) {
      return 'Today, ${DateFormat('h:mm a').format(date)}';
    } else {
      return DateFormat('MMM d, h:mm a').format(date);
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final AssetStatus status;
  final bool isSmall;

  const _StatusBadge({required this.status, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case AssetStatus.available:
        color = Colors.green;
        break;
      case AssetStatus.assigned:
        color = Colors.blue;
        break;
      case AssetStatus.maintenance:
        color = Colors.red;
        break;
      case AssetStatus.writtenOff:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 8, vertical: isSmall ? 2 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        status.toString().split('.').last.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: isSmall ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
