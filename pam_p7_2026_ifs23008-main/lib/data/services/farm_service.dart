// lib/data/services/farm_service.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/farm_model.dart';
import '../models/api_response_model.dart';
import '../../core/constants/api_constants.dart';

class FarmService {
  FarmService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ApiResponse<List<FarmModel>>> getFarms({String search = ''}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.farms}')
        .replace(queryParameters: search.isNotEmpty ? {'search': search} : null);

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final List<dynamic> jsonList = dataMap['farms'] as List<dynamic>;
      final farms = jsonList
          .map((e) => FarmModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: farms,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<FarmModel>> getFarmById(String id) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.farmById(id)}');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final farm = FarmModel.fromJson(dataMap['farm'] as Map<String, dynamic>);
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: farm,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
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
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.farms}');

    final request = http.MultipartRequest('POST', uri)
      ..fields['nama'] = nama
      ..fields['deskripsi'] = deskripsi
      ..fields['jumlah'] = jumlah.toString()
      ..fields['pakan'] = pakan;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Farm berhasil ditambahkan.',
        data: dataMap['farmId'] as String,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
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
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.farmById(id)}');

    final request = http.MultipartRequest('PUT', uri)
      ..fields['nama'] = nama
      ..fields['deskripsi'] = deskripsi
      ..fields['jumlah'] = jumlah.toString()
      ..fields['pakan'] = pakan;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Farm berhasil diperbarui.',
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<void>> deleteFarm(String id) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.farmById(id)}');
    final response = await _client.delete(uri);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return const ApiResponse(success: true, message: 'Farm berhasil dihapus.');
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  String _parseErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['message'] as String? ?? 'Gagal. Kode: ${response.statusCode}';
    } catch (_) {
      return 'Gagal. Kode: ${response.statusCode}';
    }
  }

  void dispose() => _client.close();
}
