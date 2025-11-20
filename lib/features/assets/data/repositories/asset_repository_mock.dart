import 'dart:async';
import '../../domain/entities/asset.dart';
import '../../domain/repositories/asset_repository.dart';

class AssetRepositoryMock implements AssetRepository {
  final _controller = StreamController<List<Asset>>.broadcast();
  final List<Asset> _assets = [];

  AssetRepositoryMock() {
    _seedMockData();
  }

  /// -------------------------
  /// Initial mock data
  /// -------------------------
  void _seedMockData() {
    _assets.addAll([
      Asset(
        id: '1',
        name: 'MacBook Pro M1',
        serialNumber: 'C02G123456',
        uiaNumber: 'UIA-1001',
        sectionId: 'computers',
        locationId: 'lab_1',
        unitOfMeasure: 'Piece',
        status: AssetStatus.assigned,
        assignedUserId: 'user_123',
        assignedDate: DateTime.now().subtract(const Duration(days: 30)),
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        imageUrl: '',
        customNotes: 'Assigned to John Doe',
      ),
      Asset(
        id: '2',
        name: 'Dell Latitude 5420',
        serialNumber: 'DL-987654',
        uiaNumber: 'UIA-1002',
        sectionId: 'computers',
        locationId: 'storage_room',
        unitOfMeasure: 'Piece',
        status: AssetStatus.available,
        createdAt: DateTime.now().subtract(const Duration(days: 100)),
        imageUrl: '',
        customNotes: 'Freshly imaged',
      ),
      Asset(
        id: '3',
        name: 'Epson Projector',
        serialNumber: 'EP-456789',
        uiaNumber: 'UIA-2001',
        sectionId: 'av_equipment',
        locationId: 'conference_room_a',
        unitOfMeasure: 'Piece',
        status: AssetStatus.maintenance,
        createdAt: DateTime.now().subtract(const Duration(days: 500)),
        imageUrl: '',
        customNotes: 'Bulb needs replacement',
      ),
      Asset(
        id: '4',
        name: 'Cisco Switch 2960',
        serialNumber: 'CS-112233',
        uiaNumber: 'UIA-3001',
        sectionId: 'networking',
        locationId: 'server_room',
        unitOfMeasure: 'Piece',
        status: AssetStatus.available,
        createdAt: DateTime.now().subtract(const Duration(days: 200)),
        imageUrl: '',
        customNotes: '',
      ),
      Asset(
        id: '5',
        name: 'Herman Miller Chair',
        serialNumber: 'HM-998877',
        uiaNumber: 'UIA-4001',
        sectionId: 'furniture',
        locationId: 'office_101',
        unitOfMeasure: 'Piece',
        status: AssetStatus.damaged,
        createdAt: DateTime.now().subtract(const Duration(days: 600)),
        imageUrl: '',
        customNotes: 'Armrest broken',
      ),
    ]);
  }

  void _emit() {
    _controller.add(List.unmodifiable(_assets));
  }

  /// -------------------------
  /// INTERFACE IMPLEMENTATION
  /// -------------------------

  @override
  Stream<List<Asset>> watchAllAssets() {
    // Emit current state immediately, then listen to updates
    return _controller.stream.startWith(List.unmodifiable(_assets));
  }

  @override
  Future<List<Asset>> getAllAssets() async {
    return List.unmodifiable(_assets);
  }

  @override
  Future<void> addAsset(Asset asset) async {
    _assets.add(asset);
    _emit();
  }

  @override
  Future<void> updateAsset(Asset asset) async {
    final index = _assets.indexWhere((a) => a.id == asset.id);
    if (index != -1) {
      _assets[index] = asset;
      _emit();
    }
  }

  @override
  Future<void> deleteAsset(String id) async {
    _assets.removeWhere((a) => a.id == id);
    _emit();
  }
}

// Extension to emit initial value for stream
extension StreamStartWith<T> on Stream<T> {
  Stream<T> startWith(T value) => Stream.value(value).concatWith([this]);
}

extension StreamConcat<T> on Stream<T> {
  Stream<T> concatWith(Iterable<Stream<T>> other) async* {
    yield* this;
    for (var stream in other) {
      yield* stream;
    }
  }
}
