import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/voice/data/fake_voice.dart';
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';
import 'package:souk_live/features/voice/presentation/voice_test_screen.dart';
import 'package:souk_live/l10n/aeb_fallback_localizations.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

import '../support/recording_share.dart';

void main() {
  late FakeSpeechRecognizer recognizer;
  late FakeVoiceMic mic;
  late FakeVoiceModelStore models;
  late FakeVoiceTestStore store;
  late RecordingShare share;

  setUp(() {
    recognizer = FakeSpeechRecognizer();
    mic = FakeVoiceMic();
    models = FakeVoiceModelStore();
    store = FakeVoiceTestStore();
    share = RecordingShare();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 6000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
          useDeviceCameraProvider.overrideWithValue(false),
          realVoiceEngineProvider.overrideWithValue(true),
          speechRecognizerFactoryProvider.overrideWithValue(() => recognizer),
          voiceMicProvider.overrideWithValue(mic),
          voiceModelStoreProvider.overrideWithValue(models),
          voiceTestStoreProvider.overrideWithValue(store),
          shareServiceProvider.overrideWithValue(share),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('aeb'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: aebLocalizationsDelegates,
          home: const VoiceTestScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  /// Records the phrase on screen, understood as [heard].
  Future<void> say(WidgetTester tester, String heard) async {
    recognizer.nextTexts.add(heard);
    await tap(tester, 'voiceRecord');
    if (find.byKey(const Key('voiceConsentYes')).evaluate().isNotEmpty) {
      await tap(tester, 'voiceConsentYes');
    }
    mic.feed(3000);
    await tester.tap(find.byKey(const Key('voiceRecord')));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('the size is shown and agreed to before the download', (
    tester,
  ) async {
    models
      ..state = const VoiceModelState.missing()
      ..mobileData = true;
    await open(tester);
    expect(find.byKey(const Key('voiceRecord')), findsNothing);
    expect(find.textContaining('31.2 MB'), findsWidgets);

    await tap(tester, 'voiceModelDownload');
    expect(find.textContaining('mouch wifi'), findsOneWidget);
    await tester.tap(find.text('cancel'));
    await tester.pumpAndSettle();
    expect(models.state, isA<VoiceModelMissing>());

    await tap(tester, 'voiceModelDownload');
    await tap(tester, 'voiceModelConfirm');
    expect(find.byKey(const Key('voiceRecord')), findsOneWidget);
  });

  testWidgets('a bad file is explained and can be tried again', (tester) async {
    models
      ..state = const VoiceModelState.missing()
      ..steps = const [
        VoiceModelState.downloading(1000),
        VoiceModelState.missing(problem: VoiceModelProblem.badFile),
      ];
    await open(tester);
    await tap(tester, 'voiceModelDownload');
    await tap(tester, 'voiceModelConfirm');
    expect(text(tester, 'voiceModelProblem'), contains('mouch s7i7'));
    expect(find.byKey(const Key('voiceModelDownload')), findsOneWidget);
  });

  testWidgets('a speaker reads phrases, is scored, and shares the results', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'voiceSpeakerMore');
    expect(text(tester, 'voicePhrase'), 'code 25, prix 15 dinars, quantité 3');

    await say(tester, 'code vingt-cinq prix quinze dinars quantité trois');
    expect(text(tester, 'voiceScore'), 'S7i7a');
    expect(
      find.textContaining('#025 · 15.000 DT · quantité 3'),
      findsOneWidget,
    );

    await tap(tester, 'voiceNext');
    expect(
      text(tester, 'voicePhrase'),
      'code 7, prix 8 dinars 500, quantité 1',
    );
    await say(tester, 'code sept prix huit dinars quantité un');
    expect(text(tester, 'voiceScore'), '8alta');

    await tap(tester, 'voiceNext');
    await say(tester, '');
    expect(text(tester, 'voiceScore'), 'Ma tfehmetch');

    // Asked once, recorded three times, and no name anywhere.
    expect(store.recordings, hasLength(3));
    expect(store.data.phrases.map((r) => r.score), [
      PhraseScore.correct,
      PhraseScore.wrong,
      PhraseScore.missed,
    ]);
    expect(store.data.phrases.first.speaker, 1);
    expect(store.data.phrases.last.delayMs, isNull);
    expect(text(tester, 'voiceSummary'), contains('1 s7a7, 1 8altin, 1 ma'));

    await tap(tester, 'voiceShareText');
    expect(share.texts.single, text(tester, 'voiceSummary'));
    await tap(tester, 'voiceShareCsv');
    expect(share.files['voice_test.csv']!.split('\n'), hasLength(4));
  });

  testWidgets('nothing is recorded without the speaker’s yes', (tester) async {
    await open(tester);
    await tap(tester, 'voiceRecord');
    await tester.tap(find.text('cancel'));
    await tester.pumpAndSettle();
    expect(mic.isOpen, isFalse);
    expect(store.recordings, isEmpty);
  });

  testWidgets('saying a phrase again replaces its result', (tester) async {
    await open(tester);
    await say(tester, '');
    await say(tester, 'code vingt-cinq prix quinze dinars quantité trois');
    expect(store.data.phrases.single.score, PhraseScore.correct);
  });

  testWidgets('a replay scores again but keeps the first speed', (
    tester,
  ) async {
    await open(tester);
    await say(tester, '');
    final before = store.data.phrases.single;
    recognizer.nextTexts.add(FakeSpeechRecognizer.usualText);
    await tap(tester, 'voiceReplayAll');
    final after = store.data.phrases.single;
    expect(after.score, PhraseScore.correct);
    expect((after.workMs, after.delayMs), (before.workMs, before.delayMs));
  });

  testWidgets('live: raw text, command, delay, and annuler', (tester) async {
    await open(tester);
    await tap(tester, 'voiceListen');
    mic.feed(3000);
    recognizer.hear('code vingt', isFinal: false);
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceLiveText'), contains('code vingt'));
    expect(find.byKey(const Key('voiceLiveCommand')), findsNothing);

    recognizer.hear('code vingt-cinq quantité trois');
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceLiveCommand'), contains('#025 · quantité 3'));
    expect(text(tester, 'voiceLiveDelay'), contains('0.9 s'));

    // Within 3 seconds, and before the end of the phrase.
    recognizer.hear('annuler', isFinal: false);
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceLiveCommand'), contains('annuler'));
    recognizer.hear('annuler');
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceLiveCommand'), contains('annuler'));

    // No card any more: normal speech.
    recognizer.hear('annuler');
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceLiveCommand'), 'Mahich commande');
    expect(text(tester, 'voiceLiveCount'), '0:03, 1 cartes');

    await tap(tester, 'voiceStop');
    expect(mic.isOpen, isFalse);
    expect(store.data, const VoiceTestData());
  });

  testWidgets('normal talk counts the false cards', (tester) async {
    await open(tester);
    await tap(tester, 'voiceTalk');
    mic.feed(60000);
    recognizer
      ..hear('bonjour tout le monde')
      ..hear('suivant');
    await tester.pumpAndSettle();
    await tap(tester, 'voiceStop');
    expect(store.data.talks, [const TalkResult(audioMs: 60000, falseCards: 1)]);
    expect(text(tester, 'voiceSummary'), contains('1 cartes 8altin fi 1:00'));
  });

  testWidgets('problems are explained and leave the screen usable', (
    tester,
  ) async {
    await open(tester);
    mic.answer = MicStart.denied;
    await tap(tester, 'voiceListen');
    expect(text(tester, 'voiceProblem'), contains('paramètres'));
    mic.answer = MicStart.noSound;
    await tap(tester, 'voiceListen');
    expect(text(tester, 'voiceProblem'), contains('ma ja 7atta sout'));

    mic.answer = MicStart.ok;
    await tap(tester, 'voiceListen');
    expect(find.byKey(const Key('voiceProblem')), findsNothing);
    recognizer.crash();
    await tester.pumpAndSettle();
    expect(text(tester, 'voiceProblem'), contains('El model wa9ef'));
    expect(mic.isOpen, isFalse);
    expect(recognizer.disposed, isTrue);

    recognizer = FakeSpeechRecognizer();
    await tap(tester, 'voiceListen');
    expect(find.byKey(const Key('voiceStop')), findsOneWidget);
  });

  testWidgets('going to the background closes the microphone', (tester) async {
    await open(tester);
    await tap(tester, 'voiceRecord');
    await tap(tester, 'voiceConsentYes');
    mic.feed(1000);
    expect(mic.isOpen, isTrue);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(mic.isOpen, isFalse);
    expect(store.recordings, isEmpty);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('voices can be deleted, alone or with the results', (
    tester,
  ) async {
    await open(tester);
    await say(tester, FakeSpeechRecognizer.usualText);
    await tap(tester, 'voiceDeleteRecordings');
    await tap(tester, 'voiceDeleteConfirm');
    expect(store.recordings, isEmpty);
    expect(store.data.phrases, hasLength(1));

    await say(tester, FakeSpeechRecognizer.usualText);
    await tap(tester, 'voiceDeleteSpeaker');
    await tap(tester, 'voiceDeleteConfirm');
    expect(store.recordings, isEmpty);
    expect(store.data.phrases, isEmpty);
  });
}
