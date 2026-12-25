import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/device_check_service.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/pre_live_providers.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets(
    'seller tests the phone, rehearses without orders, then goes live',
    (tester) async {
      final db = FakeBackend(latency: Duration.zero);
      addTearDown(db.dispose);
      db.items['s1-2'] = db.items['s1-2']!.copyWith(
        sellingMethod: SellingMethod.auction,
      );
      final checks = FakeDeviceCheckService(
        probe: (online: true, roundTrip: const Duration(seconds: 1)),
      );
      await pumpApp(
        tester,
        db,
        signInAsSeller: true,
        overrides: [deviceCheckServiceProvider.overrideWithValue(checks)],
      );

      await tester.tap(find.text('Go Live'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('newLive')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Test');
      await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
      await tester.tap(find.byKey(const Key('newLiveCreate')));
      await tester.pumpAndSettle();
      final live = db.lives.values.singleWhere((l) => l.sellerId == 's1');

      await tester.tap(find.byKey(const Key('techCheck')));
      await tester.pumpAndSettle();

      // A slow network warns but lets the seller start.
      Text stateOf(String key) => tester.widget<Text>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                const [
                  'Behi',
                  'rod belek',
                  'Mouch 5adem',
                  '9a3ed ntesti',
                ].contains(w.data),
          ),
        ),
      );
      expect(stateOf('ready-camera').data, 'Behi');
      expect(stateOf('ready-mic').data, 'Behi');
      expect(stateOf('ready-network').data, 'rod belek');
      expect(stateOf('ready-products').data, 'rod belek');
      expect(find.byKey(const Key('weakNetworkWarning')), findsOneWidget);
      expect(find.text('Qualité: 360p'), findsOneWidget);
      FilledButton goLive() =>
          tester.widget<FilledButton>(find.byKey(const Key('checkGoLive')));
      expect(goLive().onPressed, isNotNull);

      // No network: the live cannot start until a new test passes.
      checks.probe = (online: false, roundTrip: null);
      await scrollTo(tester, find.byKey(const Key('recheck')));
      await tester.tap(find.byKey(const Key('recheck')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('ready-network')));
      expect(stateOf('ready-network').data, 'Mouch 5adem');
      expect(goLive().onPressed, isNull);
      checks.probe = (
        online: true,
        roundTrip: const Duration(milliseconds: 100),
      );
      await scrollTo(tester, find.byKey(const Key('recheck')));
      await tester.tap(find.byKey(const Key('recheck')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weakNetworkWarning')), findsNothing);
      expect(find.text('Qualité: 720p'), findsOneWidget);

      await scrollTo(tester, find.byKey(const Key('checkSwitchCamera')));
      await tester.tap(find.byKey(const Key('checkSwitchCamera')));
      await tester.pumpAndSettle();
      expect(checks.lastFront, isFalse);

      // Rehearsal: test sales and a test auction, nothing on the server.
      final orders = db.orders.length;
      final purchases = db.purchases.length;
      final bids = db.bids.length;
      await tester.tap(find.byKey(const Key('rehearsal')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rehearsalBanner')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rehearsalPin-s1-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rehearsalBuy')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rehearsalBuy')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rehearsalAuction-s1-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rehearsalBid')));
      await tester.pumpAndSettle();
      expect(find.text('El louwel: Client test 3'), findsOneWidget);
      await tester.tap(find.byKey(const Key('rehearsalClose')));
      await tester.pumpAndSettle();
      expect(find.text('Tba3 l Client test 3'), findsOneWidget);
      await scrollTo(tester, find.byKey(const Key('rehearsalSales')));
      expect(find.text('3 test byou3'), findsOneWidget);

      expect(db.orders.length, orders);
      expect(db.purchases.length, purchases);
      expect(db.bids.length, bids);
      expect(db.items['s1-1']!.stock, 3);
      expect(db.lives[live.id]!.status, LiveStatus.scheduled);

      await tester.tap(find.byKey(const Key('rehearsalEnd')));
      await tester.pumpAndSettle();

      // Going live keeps the camera and quality the test chose.
      await tester.tap(find.byKey(const Key('checkGoLive')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(db.lives[live.id]!.status, LiveStatus.live);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SellerLiveScreen)),
      );
      expect(container.read(liveCaptureProvider(live.id)), (
        front: false,
        preset: StreamPreset.p720,
      ));
      final service = container.read(
        liveStreamServiceProvider(live.id),
      ) as FakeLiveStreamService;
      expect(service.frontCamera, isFalse);
    },
  );
}
