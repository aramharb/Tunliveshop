// Screenshots of the main screens in mock mode, for reviews of the look.
// Not part of the test suite (it lives outside test/). Run:
//   flutter test tool/screenshots/screenshots_test.dart --update-goldens
// The pictures land in tool/screenshots/out/ (ignored by git).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../../test/support/pump_app.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  const inter = '/usr/share/fonts/opentype/inter';
  const faces = [
    '$inter/Inter-Regular.otf',
    '$inter/Inter-Medium.otf',
    '$inter/Inter-SemiBold.otf',
    '$inter/Inter-Bold.otf',
  ];
  // Roboto: the Android text theme. FlutterTest: text with no family set
  // (button labels), which a phone draws in its own system font.
  await _loadFont('Roboto', faces);
  await _loadFont('FlutterTest', faces);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _loadFont('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('out/$name.png'),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('buyer screens', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db);
    await _shot(tester, '0-sign-in');
    await tester.tap(find.byKey(const Key('devLoginBuyer')));
    await _shot(tester, '1-home');
    await tester.tap(find.byKey(const Key('live-l1')));
    await _shot(tester, '2-live-room');
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('homeSearch')));
    await _shot(tester, '3-discover');
  });

  testWidgets('seller screens', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await _shot(tester, '4-seller-hub');
    await tester.tap(find.text('Go Live'));
    await _shot(tester, '5-go-live');
  });
}
