// test/unit/farm_provider_test.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs18005/data/models/api_response_model.dart';
import 'package:pam_p7_2026_ifs18005/data/models/farm_model.dart';
import 'package:pam_p7_2026_ifs18005/data/services/farm_repository.dart';
import 'package:pam_p7_2026_ifs18005/providers/farm_provider.dart';

/// Repository palsu (mock) untuk keperluan pengujian
class MockFarmRepository extends FarmRepository {
  MockFarmRepository({
    required this.mockFarms,
    this.shouldFail = false,
  });

  final List<FarmModel> mockFarms;
  final bool shouldFail;

  @override
  Future<ApiResponse<List<FarmModel>>> getFarms({String search = ''}) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal terhubung ke server.',
      );
    }
    return ApiResponse(success: true, message: 'OK', data: mockFarms);
  }

  @override
  Future<ApiResponse<FarmModel>> getFarmById(String id) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal mengambil data.',
      );
    }
    final farm = mockFarms.firstWhere(
          (f) => f.id == id,
      orElse: () => const FarmModel(
        id: 'not-found',
        nama: '',
        deskripsi: '',
        jumlah: 0,
        pakan: '',
      ),
    );
    return ApiResponse(success: true, message: 'OK', data: farm);
  }

  @override
  Future<ApiResponse<String>> createFarm({
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal menambahkan data.',
      );
    }
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: 'new-farm-uuid-1234',
    );
  }

  @override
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
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal mengubah data.',
      );
    }
    return const ApiResponse(success: true, message: 'OK');
  }

  @override
  Future<ApiResponse<void>> deleteFarm(String id) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal menghapus data.',
      );
    }
    return const ApiResponse(success: true, message: 'OK');
  }
}

void main() {
  const testFarms = [
    FarmModel(
      id: 'uuid-sapi',
      nama: 'Sapi Limosin',
      gambar: 'https://host/static/farms/sapi.png',
      deskripsi: 'Sapi potong unggul.',
      jumlah: 50,
      pakan: 'Rumput',
    ),
    FarmModel(
      id: 'uuid-kambing',
      nama: 'Kambing Etawa',
      gambar: 'https://host/static/farms/kambing.png',
      deskripsi: 'Kambing perah.',
      jumlah: 30,
      pakan: 'Dedaunan',
    ),
  ];

  group('FarmProvider', () {
    late FarmProvider provider;

    setUp(() {
      provider = FarmProvider(
        repository: MockFarmRepository(mockFarms: testFarms),
      );
    });

    tearDown(() {
      provider.dispose();
    });

    test('status awal adalah initial', () {
      expect(provider.status, equals(FarmStatus.initial));
    });

    test('loadFarms berhasil mengubah status ke success', () async {
      await provider.loadFarms();
      expect(provider.status, equals(FarmStatus.success));
      expect(provider.farms.length, equals(2));
    });

    test('loadFarms gagal mengubah status ke error', () async {
      provider = FarmProvider(
        repository: MockFarmRepository(mockFarms: [], shouldFail: true),
      );
      await provider.loadFarms();
      expect(provider.status, equals(FarmStatus.error));
      expect(provider.errorMessage, isNotEmpty);
    });

    test('updateSearchQuery memfilter daftar farm', () async {
      await provider.loadFarms();
      provider.updateSearchQuery('sapi');
      expect(provider.farms.length, equals(1));
      expect(provider.farms.first.nama, equals('Sapi Limosin'));
    });

    test('updateSearchQuery kosong menampilkan semua farm', () async {
      await provider.loadFarms();
      provider.updateSearchQuery('sapi');
      provider.updateSearchQuery('');
      expect(provider.farms.length, equals(2));
    });

    test('updateSearchQuery case-insensitive', () async {
      await provider.loadFarms();
      provider.updateSearchQuery('KAMBING');
      expect(provider.farms.length, equals(1));
      expect(provider.farms.first.nama, equals('Kambing Etawa'));
    });

    test('removeFarm berhasil menghapus farm dari list', () async {
      await provider.loadFarms();
      final success = await provider.removeFarm('uuid-sapi');
      expect(success, isTrue);
      expect(provider.farms.any((f) => f.id == 'uuid-sapi'), isFalse);
    });

    test('removeFarm gagal mengembalikan false dan set error', () async {
      provider = FarmProvider(
        repository: MockFarmRepository(mockFarms: testFarms, shouldFail: true),
      );
      await provider.loadFarms();
      final success = await provider.removeFarm('uuid-sapi');
      expect(success, isFalse);
      expect(provider.status, equals(FarmStatus.error));
    });

    test('addFarm gagal mengembalikan false dan set error', () async {
      provider = FarmProvider(
        repository: MockFarmRepository(mockFarms: testFarms, shouldFail: true),
      );
      final success = await provider.addFarm(
        nama: 'Ayam',
        deskripsi: 'Ayam kampung',
        jumlah: 100,
        pakan: 'Jagung',
      );
      expect(success, isFalse);
      expect(provider.status, equals(FarmStatus.error));
    });

    test('clearSelectedFarm mengosongkan selectedFarm', () async {
      await provider.loadFarmById('uuid-sapi');
      provider.clearSelectedFarm();
      expect(provider.selectedFarm, isNull);
    });

    test('searchQuery awal adalah string kosong', () {
      expect(provider.searchQuery, equals(''));
    });
  });
}
