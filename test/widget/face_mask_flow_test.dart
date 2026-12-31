import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/device_check_service.dart';
import 'package:souk_live/features/live/data/face_mask_store.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/domain/face_mask.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/pre_live_providers.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';

import '../support/pump_app.dart';

class _Store implements FaceMaskStore {
  _Store({this.on = false});

  bool on;

  @override
  Future<bool> read() async => on;

  @override
  Future<void> write({required bool on}) async => this.on = on;
}

void main() {
  late FakeBackend db;
  late FakeDeviceCheckService checks;
  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    checks = FakeDeviceCheckService();
  });

  Future<void> open(
    WidgetTester tester,
    String route, {
    required _Store store,
    bool supported = true,
  }) async {
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [
        deviceCheckServiceProvider.overrideWithValue(checks),
        faceMaskStoreProvider.overrideWithValue(store),
        faceMaskSupportedProvider.overrideWith((ref) => supported),
      ],
    );
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  FakeLiveStreamService service(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SellerLiveScreen)))
              .read(liveStreamServiceProvider('l1'))
          as FakeLiveStreamService;

  testWidgets('in a live: on at once, off only after a yes', (tester) async {
    final store = _Store();
    await open(tester, AppRoutes.sellerLiveFor('l1'), store: store);
    final stream = service(tester);
    expect(stream.faceMask.value, FaceMaskState.off);
    expect(find.byKey(const Key('faceMaskActive')), findsNothing);

    final button = find.byKey(const Key('toggleFaceMask'));
    await tester.tap(button);
    await tester.pump();
    expect(stream.faceMask.value, FaceMaskState.masked);
    expect(store.on, isTrue);
    await tester.pump();
    expect(find.text('Wejhek m5obbi'), findsOneWidget);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('El nes el kol bech ychoufou wejhek. Met2aked?'),
      findsOneWidget,
    );
    await tester.tap(find.text('cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(stream.faceMask.value, FaceMaskState.masked);
    expect(store.on, isTrue);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('confirmFaceMaskOff')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(stream.faceMask.value, FaceMaskState.off);
    expect(store.on, isFalse);
    expect(find.byKey(const Key('faceMaskActive')), findsNothing);
  });

  testWidgets('in a live: warns when no face is found, says why it stopped', (
    tester,
  ) async {
    await open(tester, AppRoutes.sellerLiveFor('l1'), store: _Store(on: true));
    final stream = service(tester);
    expect(stream.faceMask.value, FaceMaskState.masked);

    stream.simulate(faceMask: FaceMaskState.noFace);
    await tester.pump();
    expect(find.byKey(const Key('faceMaskNoFace')), findsOneWidget);
    expect(find.text('Ma nchoufech wejhek, ynajjem yodhher'), findsOneWidget);

    stream.simulate(
      faceMask: FaceMaskState.failed,
      faceMaskFailure: 'start, IOException: model',
    );
    await tester.pump();
    expect(
      find.text('El masque wa9ef, w9efna el taswira bech wejhek ma yodhherch'),
      findsOneWidget,
    );
    expect(find.text('start, IOException: model'), findsOneWidget);

    await tester.tap(find.byKey(const Key('faceMaskRetry')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(stream.faceMask.value, FaceMaskState.masked);
    expect(find.byKey(const Key('faceMaskFailed')), findsNothing);
    expect(find.byKey(const Key('faceMaskActive')), findsOneWidget);
  });

  testWidgets('the check opens masked and turns off without asking', (
    tester,
  ) async {
    final store = _Store(on: true);
    await open(tester, AppRoutes.liveCheckFor('l1'), store: store);
    expect(checks.lastFaceMaskOn, isTrue);
    expect(find.text('Wejhek m5obbi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('checkFaceMask')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('confirmFaceMaskOff')), findsNothing);
    expect(checks.lastMask!.state.value, FaceMaskState.off);
    expect(store.on, isFalse);

    checks.lastMask!.simulate(FaceMaskState.failed, failure: 'no-track');
    await tester.pump();
    expect(find.text('no-track'), findsOneWidget);
    final before = checks.lastMask!.turnedOn;
    await tester.tap(find.byKey(const Key('faceMaskRetry')));
    await tester.pump();
    await tester.pump();
    expect(checks.lastMask!.turnedOn, before + 1);
    expect(checks.lastMask!.state.value, FaceMaskState.masked);
  });

  testWidgets('no button where the phone cannot mask', (tester) async {
    final store = _Store(on: true);
    await open(
      tester,
      AppRoutes.liveCheckFor('l1'),
      store: store,
      supported: false,
    );
    expect(checks.lastFaceMaskOn, isFalse);
    expect(find.byKey(const Key('checkSwitchCamera')), findsOneWidget);
    expect(find.byKey(const Key('checkFaceMask')), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(AppRoutes.sellerLiveFor('l1'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('toggleMic')), findsOneWidget);
    expect(find.byKey(const Key('toggleFaceMask')), findsNothing);
  });
}
