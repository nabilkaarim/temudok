import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:temu_dokter_mobile/app.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final tempDir = await Directory.systemTemp.createTemp('temu_dokter_test');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('auth');
    await Hive.openBox<dynamic>('bookings');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TemuDokApp(),
      ),
    );

    // Tunggu splash screen menyelesaikan pengecekan sesi (termasuk
    // simulasi delay pada repository) dan navigasi ke halaman login.
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(Image), findsWidgets);
  });
}
