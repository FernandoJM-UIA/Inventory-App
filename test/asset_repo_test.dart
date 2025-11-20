import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_ibero/features/assets/data/repositories/asset_repository_mock.dart';
import 'package:inventory_ibero/features/assets/domain/entities/asset.dart';

void main() {
  late AssetRepositoryMock repository;

  setUp(() {
    repository = AssetRepositoryMock();
  });

  test('watchAllAssets emits initial data immediately', () async {
    final stream = repository.watchAllAssets();
    final assets = await stream.first;
    expect(assets, isNotEmpty);
    expect(assets.length, 4); // Initial seed data
  });

  test('addAsset updates the stream', () async {
    final newAsset = Asset(
      id: 'new_1',
      name: 'New Asset',
      serialNumber: 'SN123',
      uiaNumber: 'UIA123',
      sectionId: 'test_section',
      locationId: 'test_location',
      unitOfMeasure: 'Unit',
      status: AssetStatus.available,
      createdAt: DateTime.now(),
    );

    // Listen to stream and collect events
    final stream = repository.watchAllAssets();
    final events = <List<Asset>>[];
    final subscription = stream.listen(events.add);

    // Wait for initial emission
    await Future.delayed(Duration.zero);
    expect(events.length, 1); // Initial data

    // Add asset
    await repository.addAsset(newAsset);
    
    // Wait for update
    await Future.delayed(Duration.zero);
    
    expect(events.length, 2);
    expect(events.last.any((a) => a.id == 'new_1'), true);

    await subscription.cancel();
  });

  test('updateAsset updates the stream', () async {
    final assets = await repository.getAllAssets();
    final assetToUpdate = assets.first;
    final updatedAsset = assetToUpdate.copyWith(name: 'Updated Name');

    await repository.updateAsset(updatedAsset);

    final newAssets = await repository.getAllAssets();
    expect(newAssets.first.name, 'Updated Name');
  });

  test('deleteAsset updates the stream', () async {
    final assets = await repository.getAllAssets();
    final assetToDelete = assets.first;

    await repository.deleteAsset(assetToDelete.id);

    final newAssets = await repository.getAllAssets();
    expect(newAssets.length, 3);
    expect(newAssets.any((a) => a.id == assetToDelete.id), false);
  });
}
