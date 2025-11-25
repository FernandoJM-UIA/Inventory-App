import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/asset_providers.dart';
import '../controllers/asset_controller.dart';
import 'asset_history_list_screen.dart';

class AssetListScreen extends ConsumerWidget {
  const AssetListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetState = ref.watch(assetControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assets'),
        centerTitle: true,
      ),
      body: Builder(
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
                    subtitle: Text('UIA: ${asset.uiaNumber}'),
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
    );
  }
}
