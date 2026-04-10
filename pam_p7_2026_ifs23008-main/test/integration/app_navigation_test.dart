// test/integration/app_navigation_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs18005/app.dart';

void main() {
  group('Navigasi Aplikasi (End-to-End)', () {
    testWidgets('aplikasi berjalan dan menampilkan HomeScreen', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    });

    testWidgets('navigasi dari Home ke Plants via BottomNav', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Plants'));
      await tester.pumpAndSettle();

      expect(find.text('Plants'), findsWidgets);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('navigasi dari Home ke Farm via BottomNav', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Farm'));
      await tester.pumpAndSettle();

      expect(find.text('Farm'), findsWidgets);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('navigasi dari Home ke Profile via BottomNav', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Tentang Saya'), findsOneWidget);
    });

    testWidgets('bottom nav menampilkan empat item', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Plants'), findsOneWidget);
      expect(find.text('Farm'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('toggle dark mode mengubah tema aplikasi', (tester) async {
      await tester.pumpWidget(const DelcomPlantsApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    });

    testWidgets('toggle dark mode tetap aktif saat berpindah halaman',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.light_mode_outlined));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Plants'));
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
        });

    testWidgets('toggle dark mode tetap aktif saat pindah ke Farm',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.light_mode_outlined));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Farm'));
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
        });

    testWidgets('pencarian di halaman Plants dapat menemukan tanaman',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('Plants')));
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.search));
          await tester.pumpAndSettle();

          await tester.enterText(find.byType(TextField), 'Tomat');
          await tester.pumpAndSettle();

          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.text('Tomat'),
            ),
            findsOneWidget,
          );
        });

    testWidgets('pencarian di halaman Farm dapat menemukan hewan',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('Farm')));
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.search));
          await tester.pumpAndSettle();

          await tester.enterText(find.byType(TextField), 'Sapi');
          await tester.pumpAndSettle();

          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.text('Sapi'),
            ),
            findsOneWidget,
          );
        });

    testWidgets('navigasi kembali ke Home dari Plants menggunakan BottomNav',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('Plants')));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Home'));
          await tester.pumpAndSettle();

          expect(find.textContaining('Delcom Plants'), findsOneWidget);
        });

    testWidgets('navigasi kembali ke Home dari Farm menggunakan BottomNav',
            (tester) async {
          await tester.pumpWidget(const DelcomPlantsApp());
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('Farm')));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Home'));
          await tester.pumpAndSettle();

          expect(find.textContaining('Delcom Plants'), findsOneWidget);
        });
  });
}
