import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';
import '../controllers/history_controller.dart';
import '../widgets/asset_timeline_tile.dart';
import 'asset_history_details_screen.dart';
import 'add_asset_history_screen.dart';

class AssetHistoryListScreen extends ConsumerStatefulWidget {
  final Asset asset;

  const AssetHistoryListScreen({super.key, required this.asset});

  @override
  ConsumerState<AssetHistoryListScreen> createState() => _AssetHistoryListScreenState();
}

class _AssetHistoryListScreenState extends ConsumerState<AssetHistoryListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch history when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyControllerProvider.notifier).loadHistory(widget.asset.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset History'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Asset Summary Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.asset.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.asset.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'UIA: ${widget.asset.uiaNumber}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    widget.asset.status.toString().split('.').last.toUpperCase(),
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  backgroundColor: _getStatusColor(widget.asset.status),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          // Timeline List
          Expanded(
            child: Builder(
              builder: (context) {
                if (historyState is HistoryLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (historyState is HistoryError) {
                  return Center(child: Text('Error: ${historyState.message}'));
                } else if (historyState is HistoryLoaded) {
                  if (historyState.logs.isEmpty) {
                    return const Center(child: Text('No history found.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: historyState.logs.length,
                    itemBuilder: (context, index) {
                      final log = historyState.logs[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AssetHistoryDetailsScreen(log: log),
                            ),
                          );
                        },
                        child: AssetTimelineTile(
                          log: log,
                          isFirst: index == 0,
                          isLast: index == historyState.logs.length - 1,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddAssetHistoryScreen(assetId: widget.asset.id),
            ),
          );
        },
        label: const Text('Add Log'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(AssetStatus status) {
    switch (status) {
      case AssetStatus.available:
        return Colors.green;
      case AssetStatus.assigned:
        return Colors.blue;
      case AssetStatus.maintenance:
        return Colors.orange;
      case AssetStatus.writtenOff:
        return Colors.red;
    }
  }
}
