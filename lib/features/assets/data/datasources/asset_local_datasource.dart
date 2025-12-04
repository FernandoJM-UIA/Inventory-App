import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../domain/entities/asset.dart';

import '../models/asset_model.dart';
import '../models/asset_history_log_model.dart';
import 'asset_datasource.dart';

class AssetLocalDataSource implements AssetDataSource {
  final LocalStorageService _storage;
  static const String _assetsKey = 'assets_data';
  static const String _historyKey = 'history_data';

  AssetLocalDataSource(this._storage);

  Future<void> _ensureInitialized() async {
    final assetsString = await _storage.getString(_assetsKey);
    if (assetsString == null) {
      // Populate with mock data
      final mockAssets = [
        AssetModel(
          id: const Uuid().v4(),
          name: 'MacBook Pro M3',
          serialNumber: 'C02XYZ123',
          uiaNumber: 'UIA-2024-001',
          sectionId: 'sec1',
          locationId: 'loc1',
          unitOfMeasureId: 'uom1',
          status: AssetStatus.available,
          imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca4?auto=format&fit=crop&q=80&w=1000',
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        AssetModel(
          id: const Uuid().v4(),
          name: 'Dell XPS 15',
          serialNumber: 'DL-456-ABC',
          uiaNumber: 'UIA-2024-002',
          sectionId: 'sec1',
          locationId: 'loc2',
          unitOfMeasureId: 'uom1',
          status: AssetStatus.assigned,
          assignedUserId: 'u1', // Mock User ID
          assignedDate: DateTime.now().subtract(const Duration(days: 5)),
          imageUrl: 'https://images.unsplash.com/photo-1593642632823-8f78536788c6?auto=format&fit=crop&q=80&w=1000',
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
        ),
        AssetModel(
          id: const Uuid().v4(),
          name: 'Projector Epson',
          serialNumber: 'EPS-789-PRO',
          uiaNumber: 'UIA-2024-003',
          sectionId: 'sec2',
          locationId: 'loc3',
          unitOfMeasureId: 'uom2',
          status: AssetStatus.maintenance,
          imageUrl: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&q=80&w=1000',
          createdAt: DateTime.now().subtract(const Duration(days: 120)),
        ),
      ];
      await _saveAssets(mockAssets);
    }
  }

  Future<void> _saveAssets(List<AssetModel> assets) async {
    final jsonList = assets.map((a) => a.toJson()).toList();
    await _storage.saveString(_assetsKey, jsonEncode(jsonList));
  }

  Future<void> _saveHistory(List<AssetHistoryLogModel> logs) async {
    final jsonList = logs.map((l) => l.toJson()).toList();
    await _storage.saveString(_historyKey, jsonEncode(jsonList));
  }

  @override
  Future<List<AssetModel>> getAssets({AssetStatus? status, String? locationId}) async {
    await _ensureInitialized();
    final assetsString = await _storage.getString(_assetsKey);
    if (assetsString == null) return [];

    final List<dynamic> jsonList = jsonDecode(assetsString);
    var assets = jsonList.map((json) => AssetModel.fromJson(json)).toList();

    if (status != null) {
      assets = assets.where((a) => a.status == status).toList();
    }
    if (locationId != null) {
      assets = assets.where((a) => a.locationId == locationId).toList();
    }

    return assets;
  }

  @override
  Future<void> addAsset(AssetModel asset) async {
    final assets = await getAssets();
    assets.add(asset);
    await _saveAssets(assets);
  }

  @override
  Future<void> updateAsset(AssetModel asset) async {
    final assets = await getAssets();
    final index = assets.indexWhere((a) => a.id == asset.id);
    if (index != -1) {
      assets[index] = asset;
      await _saveAssets(assets);
    }
  }

  @override
  Future<void> deleteAsset(String id) async {
    final assets = await getAssets();
    assets.removeWhere((a) => a.id == id);
    await _saveAssets(assets);
  }

  @override
  Future<List<AssetHistoryLogModel>> getAssetHistory(String assetId) async {
    final historyString = await _storage.getString(_historyKey);
    if (historyString == null) return [];

    final List<dynamic> jsonList = jsonDecode(historyString);
    final logs = jsonList.map((json) => AssetHistoryLogModel.fromJson(json)).toList();
    
    return logs.where((l) => l.assetId == assetId).toList();
  }

  @override
  Future<void> logHistory(AssetHistoryLogModel log) async {
    final historyString = await _storage.getString(_historyKey);
    List<AssetHistoryLogModel> logs = [];
    
    if (historyString != null) {
      final List<dynamic> jsonList = jsonDecode(historyString);
      logs = jsonList.map((json) => AssetHistoryLogModel.fromJson(json)).toList();
    }
    
    logs.add(log);
    await _saveHistory(logs);
  }
}
