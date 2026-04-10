// test/screens/farm_screen_test.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p7_2026_ifs18005/core/theme/app_theme.dart';
import 'package:pam_p7_2026_ifs18005/core/theme/theme_notifier.dart';
import 'package:pam_p7_2026_ifs18005/data/models/api_response_model.dart';
import 'package:pam_p7_2026_ifs18005/data/models/farm_model.dart';
import 'package:pam_p7_2026_ifs18005/data/services/farm_repository.dart';
import 'package:pam_p7_2026_ifs18005/features/farm/farm_screen.dart';
import 'package:pam_p7_2026_ifs18005/providers/farm_provider.dart';
import 'dart:typed_data';

class MockFarmRepository extends FarmRepository {
  final List<FarmModel> farms;
  final bool shouldFail;
  MockFarmRepository(this.farms, {this.shouldFail = false});

  @override
  Future<ApiResponse<List<FarmModel>>> getFarms({String search = ''}) async {
    if (shouldFail) {
      return const ApiResponse(
          success: false, message: 'Gagal terhubung ke server.');
    }
    return ApiResponse(success: true, message: 'OK', data: farms);
  }

  @override
  Future<ApiResponse<void>> deleteFarm(String id) async =>
      const ApiResponse(success: true, message: 'OK');

  @override
  Future<ApiResponse<String>> createFarm({
    required String nama,
    required String deskripsi,
    required int jumlah,
    required String pakan,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async =>
      const ApiResponse(success: true, message: 'OK', data: 'uuid-baru');
}

Widget buildFarmScreenTest(List<FarmModel> farms, {bool shouldFail = false}) {
  final notifier = ThemeNotifier(initial: ThemeMode.light);
  final provider = FarmProvider(
    repository: MockFarmRepository(farms, shouldFail: shouldFail),
  );
  final router = GoRouter(
    initialLocation: '/farms',
    routes: [
      GoRoute(
        path: '/farms',
        builder: (_, __) => const FarmScreen(),
      ),
      GoRoute(
        path: '/farms/:id',
        builder: (_, __) => const SizedBox(),
      ),
      GoRoute(
        path: '/farms/add',
        builder: (_, __) => const SizedBox(),
      ),
    ],
  );

  return ThemeProvider(
    notifier: notifier,
    child: ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
}

void main() {
  const testFarms = [
    FarmModel(
      id: 'uuid-sapi',
      nama: 'Sapi Limosin',
      gambar: 'https://host/static/farms/sapi.png',
      deskripsi: 'Sapi potong unggul berkualitas tinggi.',
      jumlah: 50,
      pakan: 'Rumput',
    ),
    FarmModel(
      id: 'uuid-kambing',
      nama: 'Kambing Etawa',
      gambar: 'https://host/static/farms/kambing.png',
      deskripsi: 'Kambing perah penghasil susu.',
      jumlah: 30,
      pakan: 'Dedaunan',
    ),
  ];

  group('FarmScreen', () {
    testWidgets('menampilkan daftar hewan ternak dari API', (tester) async {
      await tester.pumpWidget(buildFarmScreenTest(testFarms));
      await tester.pumpAndSettle();

      expect(find.text('Sapi Limosin'), findsOneWidget);
      expect(find.text('Kambing Etawa'), findsOneWidget);
    });

    testWidgets('menampilkan pesan kosong ketika tidak ada data',
            (tester) async {
          await tester.pumpWidget(buildFarmScreenTest([]));
          await tester.pumpAndSettle();

          expect(find.text('Tidak ada data hewan ternak!'), findsOneWidget);
        });

    testWidgets('menampilkan tombol FAB untuk tambah hewan ternak',
            (tester) async {
          await tester.pumpWidget(buildFarmScreenTest(testFarms));
          await tester.pumpAndSettle();

          expect(find.byType(FloatingActionButton), findsOneWidget);
          expect(find.byIcon(Icons.add), findsOneWidget);
        });

    testWidgets('menampilkan search icon di AppBar', (tester) async {
      await tester.pumpWidget(buildFarmScreenTest(testFarms));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('menampilkan judul "Farm" di AppBar', (tester) async {
      await tester.pumpWidget(buildFarmScreenTest(testFarms));
      await tester.pumpAndSettle();

      expect(find.text('Farm'), findsWidgets);
    });

    testWidgets('menampilkan informasi populasi pada kartu hewan',
            (tester) async {
          await tester.pumpWidget(buildFarmScreenTest(testFarms));
          await tester.pumpAndSettle();

          expect(find.textContaining('Populasi:'), findsWidgets);
        });

    testWidgets('menampilkan error widget saat API gagal', (tester) async {
      await tester.pumpWidget(
          buildFarmScreenTest([], shouldFail: true));
      await tester.pumpAndSettle();

      expect(find.text('Gagal terhubung ke server.'), findsOneWidget);
    });
  });
}
