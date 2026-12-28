import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';

/// Starts the whole app in mock mode over [db] with a tall phone-sized
/// screen, and signs in with the dev button when [signInAsSeller] is set.
Future<void> pumpApp(
  WidgetTester tester,
  FakeBackend db, {
  bool? signInAsSeller,
  List<Override> overrides = const [],
}) async {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
        fakeBackendProvider.overrideWithValue(db),
        useDeviceCameraProvider.overrideWithValue(false),
        ...overrides,
      ],
      child: const SoukLiveApp(),
    ),
  );
  await tester.pumpAndSettle();
  if (signInAsSeller != null) {
    await tester.tap(
      find.byKey(Key(signInAsSeller ? 'devLoginSeller' : 'devLoginBuyer')),
    );
    await tester.pumpAndSettle();
  }
}

/// Opens the buyer's Live tab, where the lives are listed.
Future<void> openLives(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('navLive')));
  await tester.pumpAndSettle();
}

/// Scrolls the screen's main list until [finder] is built, then brings it
/// fully on screen so a tap really hits it.
Future<void> scrollTo(
  WidgetTester tester,
  Finder finder, {
  double step = 300,
}) async {
  // A focused text field scrolls itself back on screen; drop the focus first.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      step,
      scrollable: find.byType(Scrollable).first,
    );
  }
  // Centre it: at the edge a tap can land on the list's own padding.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// After Buy Now the chat with the shop opens over the live; this checks it
/// is about the product and closes it.
Future<void> closeBuyChat(WidgetTester tester) async {
  expect(find.byKey(const Key('buyChat')), findsOneWidget);
  await tester.tap(find.byKey(const Key('closeBuyChat')));
  await tester.pumpAndSettle();
}
