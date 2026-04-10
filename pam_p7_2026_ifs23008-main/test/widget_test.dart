// test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs18005/app.dart';

void main() {
  testWidgets('aplikasi dapat dirender tanpa error', (WidgetTester tester) async {
    await tester.pumpWidget(const DelcomPlantsApp());
    await tester.pumpAndSettle();

    // Aplikasi berhasil render dan menampilkan HomeScreen
    expect(find.text('Home'), findsOneWidget);
  });
}
