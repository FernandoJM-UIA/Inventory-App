import 'package:flutter/material.dart';
import '../../domain/entities/asset_history_log.dart';
import 'package:intl/intl.dart';

class AssetHistoryDetailsScreen extends StatelessWidget {
  final AssetHistoryLog log;

  const AssetHistoryDetailsScreen({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big Timestamp
            Center(
              child: Column(
                children: [
                  Text(
                    DateFormat('MMM d, yyyy').format(log.timestamp),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  Text(
                    DateFormat('h:mm a').format(log.timestamp),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Action Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Icon(
                    _getActionIcon(log.action),
                    size: 48,
                    color: _getActionColor(log.action),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    log.action.toString().split('.').last.toUpperCase(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _getActionColor(log.action),
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    log.notes,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Actor Info
            const Text(
              'PERFORMED BY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                log.performedByUserId, // Ideally fetch user name
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Administrator'),
            ),

            if (log.targetUserId != null) ...[
              const SizedBox(height: 24),
              const Text(
                'AFFECTED USER',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: const Icon(Icons.person_outline, color: Colors.white),
                ),
                title: Text(
                  log.targetUserId!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Employee'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getActionColor(AssetAction action) {
    switch (action) {
      case AssetAction.created:
        return Colors.green;
      case AssetAction.assigned:
        return Colors.blue;
      case AssetAction.returned:
        return Colors.orange;
      case AssetAction.maintenance:
        return Colors.red;
      case AssetAction.audit:
        return Colors.purple;
    }
  }

  IconData _getActionIcon(AssetAction action) {
    switch (action) {
      case AssetAction.created:
        return Icons.add_circle_outline;
      case AssetAction.assigned:
        return Icons.person_add_alt_1;
      case AssetAction.returned:
        return Icons.assignment_return;
      case AssetAction.maintenance:
        return Icons.build;
      case AssetAction.audit:
        return Icons.fact_check;
    }
  }
}
