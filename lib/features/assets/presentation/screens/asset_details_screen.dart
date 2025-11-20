import 'package:flutter/material.dart';
import '../../domain/entities/asset.dart';
import 'asset_form_screen.dart';

class AssetDetailsScreen extends StatelessWidget {
  final Asset asset;

  const AssetDetailsScreen({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AssetFormScreen(existingAsset: asset),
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
              _DetailRow(label: "Serial Number", value: asset.serialNumber),
              _DetailRow(label: "UIA Number", value: asset.uiaNumber),
              _DetailRow(label: "Asset ID", value: asset.id),
            ],
          ),
          const SizedBox(height: 24),
          _DetailSection(
            title: "Categorization",
            children: [
              _DetailRow(label: "Section", value: asset.sectionId),
              _DetailRow(label: "Location", value: asset.locationId),
              _DetailRow(label: "Unit", value: asset.unitOfMeasure),
            ],
          ),
          const SizedBox(height: 24),
          _DetailSection(
            title: "Status & Assignment",
            children: [
              _DetailRow(
                label: "Status",
                value: asset.status.name.toUpperCase(),
                valueColor: _getStatusColor(asset.status),
              ),
              _DetailRow(
                  label: "Assigned To",
                  value: asset.assignedUserId ?? "Unassigned"),
              if (asset.assignedDate != null)
                _DetailRow(
                    label: "Assigned Date",
                    value: asset.assignedDate.toString().split(' ')[0]),
            ],
          ),
          const SizedBox(height: 24),
          if (asset.customNotes.isNotEmpty)
            _DetailSection(
              title: "Notes",
              children: [
                Text(asset.customNotes,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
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
      case AssetStatus.damaged:
      case AssetStatus.maintenance:
      case AssetStatus.retired:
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
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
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
