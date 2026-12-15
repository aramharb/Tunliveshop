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
