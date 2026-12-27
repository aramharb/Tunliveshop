import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';
import 'package:souk_live/features/voice/presentation/voice_test_screen.dart';

import '../support/pump_app.dart';

/// Runs twice in CI: as usual, and with `--dart-define=VOICE_TEST=true` before
/// the voice test APK is built.
void main() {
  testWidgets('the voice test exists only in its own build', (tester) async {
    await pumpApp(
      tester,
      FakeBackend(latency: Duration.zero),
      signInAsSeller: false,
      overrides: [realVoiceEngineProvider.overrideWithValue(false)],
    );
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('signOut')));

    final tile = find.byKey(const Key('voiceTest'));
    if (voiceTestBuild) {
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.byType(VoiceTestScreen), findsOneWidget);
    } else {
      expect(tile, findsNothing);
      router.go(AppRoutes.voiceTest);
      await tester.pumpAndSettle();
      expect(find.byType(VoiceTestScreen), findsNothing);
    }
  });
}
