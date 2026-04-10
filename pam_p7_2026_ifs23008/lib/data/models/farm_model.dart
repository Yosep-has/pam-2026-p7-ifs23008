// lib/data/models/farm_model.dart

import '../../core/constants/api_constants.dart';

/// Model data untuk hewan ternak
class FarmModel {
  const FarmModel({
    this.id,
    required this.nama,
    this.gambar = '',
    this.pathGambar = '',
    required this.deskripsi,
    required this.jumlah,
    required this.pakan,
  });

  /// UUID dari database
  final String? id;
  final String nama;

  /// URL publik gambar — dibangun dari pathGambar jika field 'gambar' tidak ada di response
  final String gambar;

  /// Path relatif file di server, contoh: "uploads/farms/uuid.jpg"
  final String pathGambar;

  final String deskripsi;
  final int jumlah;
  final String pakan;

  factory FarmModel.fromJson(Map<String, dynamic> json) {
    final pathGambar = json['pathGambar'] as String? ?? '';

    // BE Ktor mengembalikan pathGambar (relatif), bukan gambar (URL lengkap).
    // Bangun URL lengkap dari baseUrl + pathGambar jika field 'gambar' kosong.
    final gambarFromApi = json['gambar'] as String? ?? '';
    final gambar = gambarFromApi.isNotEmpty
        ? gambarFromApi
        : (pathGambar.isNotEmpty
        ? '${ApiConstants.baseUrl}$pathGambar'
        : '');

    return FarmModel(
      id: json['id'] as String?,
      nama: json['nama'] as String? ?? '',
      gambar: gambar,
      pathGambar: pathGambar,
      deskripsi: json['deskripsi'] as String? ?? '',
      jumlah: json['jumlah'] as int? ?? 0,
      pakan: json['pakan'] as String? ?? '',
    );
  }

  FarmModel copyWith({
    String? id,
    String? nama,
    String? gambar,
    String? pathGambar,
    String? deskripsi,
    int? jumlah,
    String? pakan,
  }) {
    return FarmModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      gambar: gambar ?? this.gambar,
      pathGambar: pathGambar ?? this.pathGambar,
      deskripsi: deskripsi ?? this.deskripsi,
      jumlah: jumlah ?? this.jumlah,
      pakan: pakan ?? this.pakan,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is FarmModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'FarmModel(id: $id, nama: $nama)';
}