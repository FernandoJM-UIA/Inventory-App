import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/master_data/presentation/controllers/master_data_controller.dart';
import 'package:inventory_ibero/features/master_data/presentation/providers/master_data_providers.dart';
import 'package:inventory_ibero/features/master_data/domain/entities/master_data.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';
import '../controllers/asset_controller.dart';
import 'asset_history_list_screen.dart';
import 'asset_form_screen.dart';

class AssetListScreen extends ConsumerStatefulWidget {
  const AssetListScreen({super.key});

  @override
  ConsumerState<AssetListScreen> createState() => _AssetListScreenState();
}

class _AssetListScreenState extends ConsumerState<AssetListScreen> {
  AssetStatus? _selectedStatus;
  String? _selectedLocationId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(assetControllerProvider.notifier).loadAssets();
    });
  }

  void _onFilterChanged() {
    ref.read(assetControllerProvider.notifier).loadAssets(
          status: _selectedStatus,
          locationId: _selectedLocationId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final assetState = ref.watch(assetControllerProvider);
    final locationsState = ref.watch(masterDataControllerProvider(MasterDataType.building));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assets'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<AssetStatus>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All')),
                          ...AssetStatus.values.map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.toString().split('.').last.toUpperCase()),
                              )),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedStatus = val);
                          _onFilterChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedLocationId,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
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
                          _onFilterChanged();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // List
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
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: assetState.assets.length,
                    itemBuilder: (context, index) {
                      final asset = assetState.assets[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              asset.imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                          title: Text(asset.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('UIA: ${asset.uiaNumber}\n${asset.status.name.toUpperCase()}', style: const TextStyle(fontSize: 12)),
                          isThreeLine: true,
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AssetHistoryListScreen(asset: asset),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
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
              builder: (_) => const AssetFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
