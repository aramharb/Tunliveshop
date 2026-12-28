import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

void main() {
  testWidgets('dev login as seller, go live, pin, and see buyers in order', (
    tester,
  ) async {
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
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Live test');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const Key('newLiveCreate')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();

    // No item check any more: Go live is enabled at once (scope 18.2).
    final goLive = tester.widget<FilledButton>(find.byKey(const Key('goLive')));
    expect(goLive.onPressed, isNotNull);
    expect(find.byKey(const Key('item-s1-1')), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();

    // The seller pins a product, then a buyer's Buy Now shows in order.
    await tester.tap(find.byKey(const Key('openLiveShop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pin-s1-1')));
    await tester.pumpAndSettle();
    // Close the shop by tapping above it, on the video.
    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();
    final liveId = db.lives.values.singleWhere((l) => l.sellerId == 's1').id;
    expect(db.pinned[liveId], 's1-1');
    await tester.runAsync(
      () => FakePurchaseRepository(
        db,
      ).buyNow(purchaseId: 'p1', liveId: liveId, itemId: 's1-1', buyerId: 'b2'),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('tab-buyers')));
    await tester.pumpAndSettle();
    expect(find.text('1. Mariem'), findsOneWidget);
    expect(find.byKey(const Key('pass-p1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('closeSellerPanel')));
    await tester.pumpAndSettle();
    // Leave the live screen so its fake-buyer timer stops.
    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmEndLive')));
    await tester.pumpAndSettle();
  });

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
    expect(find.text('Hub'), findsNothing);
    await tester.tap(find.byKey(const Key('navLive')));
    await tester.pumpAndSettle();
    expect(find.text('Hub'), findsNothing);
    expect(find.text('Sbadri jdod w mosta3mlin, soum mezyen'), findsOneWidget);
  });
}
