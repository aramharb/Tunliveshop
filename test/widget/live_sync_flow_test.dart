import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer misses changes while offline and gets them back on '
      'reconnect', (tester) async {
    var now = DateTime(2026, 12, 15, 22);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));

    Text viewers() => tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('syncedViewers')),
        matching: find.byType(Text),
      ),
    );
    expect(viewers().data, '128');

    // Online: a change arrives at once.
    now = now.add(const Duration(seconds: 1));
    db.addLive(db.lives['l1']!.copyWith(viewerCount: 140));
    await tester.pumpAndSettle();
    expect(viewers().data, '140');

    final service = ProviderScope.containerOf(
      tester.element(find.byType(LiveRoomScreen)),
    ).read(liveStreamServiceProvider('l1')) as FakeLiveStreamService;
    service.simulate(state: const LiveReconnecting());
    await tester.pump();
    now = now.add(const Duration(seconds: 1));
    db.addLive(db.lives['l1']!.copyWith(viewerCount: 300));
    await tester.pumpAndSettle();
    // The event was lost on the dropped connection.
    expect(viewers().data, '140');

    service.simulate(state: const LiveOnAir());
    await tester.pumpAndSettle();
    expect(viewers().data, '300');
  });
}
