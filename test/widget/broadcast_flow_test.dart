import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('seller uses the broadcast controls and confirms the end', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'On air');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();

    // The mock connection takes a moment.
    await tester.pump(const Duration(seconds: 1));
    final live = db.lives.values.singleWhere((l) => l.sellerId == 's1');
    expect(db.lives[live.id]!.startedAt, isNotNull);
    expect(find.byKey(const Key('viewerCount')), findsOneWidget);
    expect(find.byKey(const Key('elapsed')), findsOneWidget);
    expect(find.text('Connexion behya barcha'), findsOneWidget);

    final service = ProviderScope.containerOf(
      tester.element(find.byType(SellerLiveScreen)),
    ).read(liveStreamServiceProvider(live.id)) as FakeLiveStreamService;

    await tester.tap(find.byKey(const Key('toggleMic')));
    await tester.pump();
    expect(service.micMuted, isTrue);
    await tester.tap(find.byKey(const Key('switchCamera')));
    await tester.pump();
    expect(service.frontCamera, isFalse);
    await tester.tap(find.byKey(const Key('toggleCamera')));
    await tester.pump();
    expect(service.cameraMuted, isTrue);
    expect(find.text('El camera tafya'), findsOneWidget);
    final switchButton = tester.widget<IconButton>(
      find.byKey(const Key('switchCamera')),
    );
    expect(switchButton.onPressed, isNull);

    // A network drop shows a clear message, then goes away.
    service.simulate(
      state: const LiveReconnecting(),
      quality: LinkQuality.poor,
    );
    await tester.pump();
    expect(find.byKey(const Key('reconnectMessage')), findsOneWidget);
    expect(find.text('Connexion dh3ifa'), findsOneWidget);
    service.simulate(state: const LiveOnAir(), quality: LinkQuality.good);
    await tester.pump();
    expect(find.byKey(const Key('reconnectMessage')), findsNothing);

    // Ending asks first; "cancel" keeps the live on.
    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('cancel'));
    await tester.pumpAndSettle();
    expect(db.lives[live.id]!.status, LiveStatus.live);
    await tester.tap(find.byKey(const Key('endLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmEndLive')));
    await tester.pumpAndSettle();
    expect(db.lives[live.id]!.status, LiveStatus.ended);
  });
}
