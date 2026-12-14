import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';

void main() {
  testWidgets(
    'dev login as seller, new live, Go live disabled until an item is checked',
    (tester) async {
      final db = FakeBackend(latency: Duration.zero);
      addTearDown(db.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
            fakeBackendProvider.overrideWithValue(db),
            useDeviceCameraProvider.overrideWithValue(false),
          ],
          child: const SoukLiveApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Signed out: the login screen with the test buttons.
      expect(find.byKey(const Key('devLoginSeller')), findsOneWidget);
      await tester.tap(find.byKey(const Key('devLoginSeller')));
      await tester.pumpAndSettle();

      // Seller sees the Studio tab.
      await tester.tap(find.text('Studio'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('newLive')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('newLiveTitle')),
        'Live test',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('newLiveCreate')));
      await tester.pumpAndSettle();

      FilledButton goLive() =>
          tester.widget<FilledButton>(find.byKey(const Key('goLive')));
      expect(goLive().onPressed, isNull);

      // Check all five points of one item.
      await tester.tap(find.byKey(const Key('item-s1-1')));
      await tester.pumpAndSettle();
      final boxes = find.byType(CheckboxListTile);
      expect(boxes, findsNWidgets(5));
      for (var i = 0; i < 5; i++) {
        await tester.tap(boxes.at(i));
        await tester.pumpAndSettle();
      }
      expect(goLive().onPressed, isNotNull);
    },
  );

  testWidgets('buyers do not see the Studio tab', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
          fakeBackendProvider.overrideWithValue(db),
        ],
        child: const SoukLiveApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('devLoginBuyer')));
    await tester.pumpAndSettle();
    expect(find.text('Studio'), findsNothing);
    expect(find.text('Sbadri jdod w mosta3mlin, soum mezyen'), findsOneWidget);
  });
}
