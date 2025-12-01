import 'dart:async';
import '../../domain/entities/asset.dart';
import '../../domain/entities/asset_history_log.dart';
import '../models/asset_model.dart';
import '../models/asset_history_log_model.dart';
import 'asset_datasource.dart';

class AssetInMemoryDataSource implements AssetDataSource {
  static final AssetInMemoryDataSource _instance = AssetInMemoryDataSource._internal();
  factory AssetInMemoryDataSource() => _instance;
  AssetInMemoryDataSource._internal();

  final List<AssetModel> _assets = [
    AssetModel(
      id: '1',
      name: 'MacBook Pro 16"',
      serialNumber: 'C02XYZ123',
      uiaNumber: 'UIA-2024-001',
      sectionId: 'SEC-001',
      locationId: 'LOC-A1',
      unitOfMeasureId: 'UNIT-1',
      status: AssetStatus.available,
      imageUrl: 'https://placehold.co/600x400/png',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    AssetModel(
      id: '2',
      name: 'Dell XPS 15',
      serialNumber: 'DELL-456',
      uiaNumber: 'UIA-2024-002',
      sectionId: 'SEC-001',
      locationId: 'LOC-A2',
      unitOfMeasureId: 'UNIT-1',
      status: AssetStatus.assigned,
      assignedUserId: 'USER-001',
      authorizerName: 'Admin User',
      assignedDate: DateTime.now().subtract(const Duration(days: 5)),
      imageUrl: 'https://placehold.co/600x400/png',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];

  final List<AssetHistoryLogModel> _historyLogs = [
    AssetHistoryLogModel(
      id: 'LOG-001',
      assetId: '1',
      action: AssetAction.created,
      performedByUserId: 'ADMIN-001',
      timestamp: DateTime.now().subtract(const Duration(days: 30)),
      notes: 'Initial asset creation',
    ),
    AssetHistoryLogModel(
      id: 'LOG-002',
      assetId: '2',
      action: AssetAction.created,
      performedByUserId: 'ADMIN-001',
      timestamp: DateTime.now().subtract(const Duration(days: 20)),
      notes: 'Initial asset creation',
    ),
    AssetHistoryLogModel(
      id: 'LOG-003',
      assetId: '2',
      action: AssetAction.assigned,
      performedByUserId: 'ADMIN-001',
      targetUserId: 'USER-001',
      timestamp: DateTime.now().subtract(const Duration(days: 5)),
      notes: 'Assigned to John Doe',
    ),
  ];

  @override
  Future<List<AssetModel>> getAssets({AssetStatus? status, String? locationId}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _assets.where((asset) {
      if (status != null && asset.status != status) return false;
      if (locationId != null && asset.locationId != locationId) return false;
      // Exclude writtenOff unless specifically asked? 
      // For now, include all matching filters.
      return true;
    }).toList();
  }

  @override
  Future<void> addAsset(AssetModel asset) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _assets.add(asset);
  }

  @override
  Future<void> updateAsset(AssetModel asset) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _assets.indexWhere((a) => a.id == asset.id);
    if (index != -1) {
      _assets[index] = asset;
    } else {
      throw Exception("Asset not found");
    }
  }

  @override
  Future<void> deleteAsset(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _assets.indexWhere((a) => a.id == id);
    if (index != -1) {
      final asset = _assets[index];
      // Soft delete: set status to writtenOff
      _assets[index] = AssetModel(
        id: asset.id,
        name: asset.name,
        serialNumber: asset.serialNumber,
        uiaNumber: asset.uiaNumber,
        sectionId: asset.sectionId,
        locationId: asset.locationId,
        unitOfMeasureId: asset.unitOfMeasureId,
        status: AssetStatus.writtenOff,
        assignedUserId: null, // Clear assignment
        authorizerName: null,
        assignedDate: null,
        deadlineDate: null,
        imageUrl: asset.imageUrl,
        createdAt: asset.createdAt,
        customNotes: asset.customNotes,
      );
    } else {
      throw Exception("Asset not found");
    }
  }

  @override
  Future<List<AssetHistoryLogModel>> getAssetHistory(String assetId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _historyLogs.where((log) => log.assetId == assetId).toList();
  }

  @override
  Future<void> logHistory(AssetHistoryLogModel log) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _historyLogs.add(log);
  }
}
