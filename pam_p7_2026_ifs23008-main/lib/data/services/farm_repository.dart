// lib/data/services/farm_repository.dart

import 'dart:io';
import 'dart:typed_data';
import '../models/farm_model.dart';
import '../models/api_response_model.dart';
import 'farm_service.dart';

class FarmRepository {
  FarmRepository({FarmService? service})
      : _service = service ?? FarmService();

  final FarmService _service;

  Future<ApiResponse<List<FarmModel>>> getFarms({String search = ''}) async {
    try {
      return await _service.getFarms(search: search);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<FarmModel>> getFarmById(String id) async {
    try {
      return await _service.getFarmById(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<String>> createFarm({
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.createFarm(
        nama: nama,
        deskripsi: deskripsi,
        jumlah: jumlah,
        pakan: pakan,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> updateFarm({
    required String id,
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.updateFarm(
        id: id,
        nama: nama,
        deskripsi: deskripsi,
        jumlah: jumlah,
        pakan: pakan,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> deleteFarm(String id) async {
    try {
      return await _service.deleteFarm(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }
}
