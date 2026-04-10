// test/unit/farm_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs18005/data/models/farm_model.dart';

void main() {
  group('FarmModel', () {
    const uuid = '660e8400-e29b-41d4-a716-446655440001';

    const farm = FarmModel(
      id: uuid,
      nama: 'Sapi Limosin',
      gambar: 'https://pam-2026-p4-ifs23008-be.yosep.fun:8080/static/farms/uuid.png',
      pathGambar: 'uploads/farms/uuid.png',
      deskripsi: 'Sapi potong berkualitas tinggi.',
      jumlah: 50,
      pakan: 'Rumput dan dedak',
    );

    test('membuat objek dengan semua field yang benar', () {
      expect(farm.id, equals(uuid));
      expect(farm.nama, equals('Sapi Limosin'));
      expect(farm.jumlah, equals(50));
      expect(farm.pakan, equals('Rumput dan dedak'));
      expect(farm.gambar, contains('/static/farms/'));
    });

    test('fromJson memetakan field dengan benar', () {
      final json = {
        'id': uuid,
        'nama': 'Sapi Limosin',
        'gambar': 'https://pam-2026-p4-ifs23008-be.yosep.fun:8080/static/farms/uuid.png',
        'pathGambar': 'uploads/farms/uuid.png',
        'deskripsi': 'Sapi potong berkualitas tinggi.',
        'jumlah': 50,
        'pakan': 'Rumput dan dedak',
      };
      final result = FarmModel.fromJson(json);
      expect(result.id, equals(uuid));
      expect(result.nama, equals('Sapi Limosin'));
      expect(result.jumlah, equals(50));
      expect(result.pakan, equals('Rumput dan dedak'));
      expect(result.gambar, contains('http'));
    });

    test('fromJson menggunakan nilai default saat field null', () {
      final json = <String, dynamic>{
        'id': uuid,
        'nama': null,
        'jumlah': null,
        'pakan': null,
        'deskripsi': null,
      };
      final result = FarmModel.fromJson(json);
      expect(result.nama, equals(''));
      expect(result.jumlah, equals(0));
      expect(result.pakan, equals(''));
      expect(result.deskripsi, equals(''));
    });

    test('copyWith mengubah hanya field yang diberikan', () {
      final updated = farm.copyWith(nama: 'Kambing Etawa', jumlah: 30);
      expect(updated.nama, equals('Kambing Etawa'));
      expect(updated.jumlah, equals(30));
      expect(updated.id, equals(farm.id));
      expect(updated.pakan, equals(farm.pakan));
      expect(updated.deskripsi, equals(farm.deskripsi));
    });

    test('dua objek dengan UUID yang sama dianggap equal', () {
      const other = FarmModel(
        id: uuid,
        nama: 'Nama Berbeda',
        deskripsi: '-',
        jumlah: 999,
        pakan: '-',
      );
      expect(farm, equals(other));
    });

    test('hashCode sama untuk objek dengan UUID yang sama', () {
      const other = FarmModel(
        id: uuid,
        nama: 'Lainnya',
        deskripsi: '-',
        jumlah: 1,
        pakan: '-',
      );
      expect(farm.hashCode, equals(other.hashCode));
    });

    test('toString menampilkan id dan nama farm', () {
      expect(farm.toString(), contains('Sapi Limosin'));
      expect(farm.toString(), contains(uuid));
    });
  });
}
