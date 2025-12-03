import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/asset.dart';
import '../providers/asset_providers.dart';
import '../controllers/history_controller.dart';
import 'asset_form_screen.dart';
import '../widgets/asset_timeline_tile.dart';

class AssetDetailsScreen extends ConsumerStatefulWidget {
  final Asset asset;

  const AssetDetailsScreen({super.key, required this.asset});

  @override
  ConsumerState<AssetDetailsScreen> createState() => _AssetDetailsScreenState();
}

class _AssetDetailsScreenState extends ConsumerState<AssetDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyControllerProvider.notifier).loadHistory(widget.asset.id);
    });
  }

  Future<void> _returnAsset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Return Asset?'),
        content: const Text('This will mark the asset as Available and unassign the user.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Return'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(assetControllerProvider.notifier).returnAsset(widget.asset.id, 'Returned via App');
      if (mounted) {
        Navigator.pop(context); // Close details to refresh list or stay and refresh?
        // Ideally we stay and refresh, but asset object passed in might be stale.
        // For now, let's pop.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(historyControllerProvider);
    // We might want to watch the specific asset from the list to get updates, 
    // but for now we use the passed asset. 
    // TODO: optimization - watch asset by ID.

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AssetFormScreen(existingAsset: widget.asset),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailSection(
            title: "Identification",
            children: [
              _DetailRow(label: "Serial Number", value: widget.asset.serialNumber),
              _DetailRow(label: "UIA Number", value: widget.asset.uiaNumber),
              _DetailRow(label: "Asset ID", value: widget.asset.id),
            ],
          ),
          const SizedBox(height: 24),
          _DetailSection(
            title: "Categorization",
            children: [
              _DetailRow(label: "Section", value: widget.asset.sectionId),
              _DetailRow(label: "Location", value: widget.asset.locationId),
              _DetailRow(label: "Unit", value: widget.asset.unitOfMeasure),
            ],
          ),
          const SizedBox(height: 24),
          _DetailSection(
            title: "Status & Assignment",
            children: [
              _DetailRow(
                label: "Status",
                value: widget.asset.status.name.toUpperCase(),
                valueColor: _getStatusColor(widget.asset.status),
              ),
              _DetailRow(
                  label: "Assigned To",
                  value: widget.asset.assignedUserId ?? "Unassigned"),
              if (widget.asset.assignedDate != null)
                _DetailRow(
                    label: "Assigned Date",
                    value: widget.asset.assignedDate.toString().split(' ')[0]),
              
              if (widget.asset.status == AssetStatus.assigned) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _returnAsset,
                    icon: const Icon(Icons.assignment_return),
                    label: const Text("Return to Stock"),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          if (widget.asset.customNotes?.isNotEmpty ?? false)
            _DetailSection(
              title: "Notes",
              children: [
                Text(widget.asset.customNotes!,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          const SizedBox(height: 24),
          Text(
            "History",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          if (historyState is HistoryLoading)
            const Center(child: CircularProgressIndicator())
          else if (historyState is HistoryLoaded)
            ...historyState.logs.map((log) => AssetTimelineTile(
                  log: log,
                  isFirst: historyState.logs.first == log,
                  isLast: historyState.logs.last == log,
                ))
          else
            const Text("No history available"),
        ],
      ),
    );
  }

  Color _getStatusColor(AssetStatus status) {
    switch (status) {
      case AssetStatus.available:
        return Colors.green;
      case AssetStatus.assigned:
        return Colors.orange;
      case AssetStatus.maintenance:
      case AssetStatus.writtenOff:
        return Colors.red;
    }
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
