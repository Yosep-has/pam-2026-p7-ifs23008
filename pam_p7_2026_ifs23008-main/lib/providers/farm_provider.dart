// lib/providers/farm_provider.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/farm_model.dart';
import '../data/services/farm_repository.dart';

enum FarmStatus { initial, loading, success, error }

class FarmProvider extends ChangeNotifier {
  FarmProvider({FarmRepository? repository})
      : _repository = repository ?? FarmRepository();

  final FarmRepository _repository;

  FarmStatus _status = FarmStatus.initial;
  List<FarmModel> _farms = [];
  FarmModel? _selectedFarm;
  String _errorMessage = '';
  String _searchQuery = '';

  FarmStatus get status => _status;
  FarmModel? get selectedFarm => _selectedFarm;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<FarmModel> get farms {
    if (_searchQuery.isEmpty) return List.unmodifiable(_farms);
    return _farms
        .where((f) => f.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> loadFarms() async {
    _setStatus(FarmStatus.loading);
    final result = await _repository.getFarms();
    if (result.success && result.data != null) {
      _farms = result.data!;
      _setStatus(FarmStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(FarmStatus.error);
    }
  }

  Future<void> loadFarmById(String id) async {
    _setStatus(FarmStatus.loading);
    final result = await _repository.getFarmById(id);
    if (result.success && result.data != null) {
      _selectedFarm = result.data;
      _setStatus(FarmStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(FarmStatus.error);
    }
  }

  Future<bool> addFarm({
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(FarmStatus.loading);
    final result = await _repository.createFarm(
      nama: nama,
      deskripsi: deskripsi,
      jumlah: jumlah,
      pakan: pakan,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadFarms();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(FarmStatus.error);
    return false;
  }

  Future<bool> editFarm({
    required String id,
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(FarmStatus.loading);
    final result = await _repository.updateFarm(
      id: id,
      nama: nama,
      deskripsi: deskripsi,
      jumlah: jumlah,
      pakan: pakan,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadFarmById(id);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(FarmStatus.error);
    return false;
  }

  Future<bool> removeFarm(String id) async {
    _setStatus(FarmStatus.loading);
    final result = await _repository.deleteFarm(id);
    if (result.success) {
      _farms.removeWhere((f) => f.id == id);
      _setStatus(FarmStatus.success);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(FarmStatus.error);
    return false;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSelectedFarm() {
    _selectedFarm = null;
    notifyListeners();
  }

  void _setStatus(FarmStatus status) {
    _status = status;
    notifyListeners();
  }
}
