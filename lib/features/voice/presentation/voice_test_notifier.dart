import 'dart:async';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';
import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/domain/voice_test_phrase.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';

part 'voice_test_notifier.freezed.dart';
part 'voice_test_notifier.g.dart';

enum VoiceActivity {
  idle,
  loading,
  recording,

  /// "Done" was pressed: a little more sound is kept, as in a live.
  finishing,
  recognizing,
  replaying,
  listening,

  /// Normal selling talk, to count the false cards.
  talking,
}

enum VoiceProblem { micDenied, noSound, engineFailed }

@freezed
abstract class VoiceTestState with _$VoiceTestState {
  const factory VoiceTestState({
    @Default(practiceSpeaker) int speaker,
    @Default(VoiceRound.quiet) VoiceRound round,
    @Default(0) int phraseIndex,
    @Default(VoiceActivity.idle) VoiceActivity activity,
    VoiceProblem? problem,
    @Default(VoiceTestData()) VoiceTestData data,

    /// Speakers who agreed to be recorded.
    @Default(<int>{}) Set<int> agreed,

    /// Live listening: the words so far, and the last finished phrase.
    @Default('') String liveText,
    VoiceParse? liveParse,
    int? liveDelayMs,
    @Default(0) int liveCards,
    @Default(0) int liveSeconds,
    @Default(0) int replayed,
  }) = _VoiceTestState;

  const VoiceTestState._();

  VoiceTestPhrase get phrase => voiceTestPhrases[phraseIndex];

  bool get isIdle => activity == VoiceActivity.idle;

  bool get isLive =>
      activity == VoiceActivity.listening || activity == VoiceActivity.talking;

  PhraseResult? resultOf(int phrase) => data.phrases
      .where(
        (r) => r.speaker == speaker && r.round == round && r.phrase == phrase,
      )
      .firstOrNull;
}

/// Runs the recognition test of P4-10 on this phone.
@riverpod
class VoiceTest extends _$VoiceTest {
  /// Sound kept after "done", so the end of a phrase is heard as in a live.
  static const Duration tail = Duration(milliseconds: 1500);

  /// A forgotten recording stops by itself.
  static const int _maxRecordingMs = 20000;

  /// How long a card can be cancelled (ADR 0019).
  static const int _cardMs = 3000;

  SpeechRecognizer? _recognizer;
  StreamSubscription<SpeechUpdate>? _updates;
  final BytesBuilder _sound = BytesBuilder();
  int _liveBlocks = 0;
  int _cardUntilMs = 0;

  /// "annuler" was already obeyed in the phrase still being said.
  bool _cancelled = false;

  /// Changes whenever the work in progress is dropped.
  int _run = 0;

  late VoiceMic _mic;
  late VoiceTestStore _store;

  @override
  VoiceTestState build() {
    _mic = ref.watch(voiceMicProvider);
    _store = ref.watch(voiceTestStoreProvider);
    // The model was deleted: let go of the engine that uses it.
    ref.listen(voiceModelProvider, (_, model) {
      if (model is! VoiceModelReady) _closeEngine();
    });
    ref.onDispose(() {
      _run++;
      unawaited(_mic.stop());
      _closeEngine();
    });
    unawaited(
      _store.load().then((data) {
        if (ref.mounted) state = state.copyWith(data: data);
      }),
    );
    return const VoiceTestState();
  }

  void setSpeaker(int speaker) {
    if (!state.isIdle || speaker < 0 || speaker > 99) return;
    state = state.copyWith(speaker: speaker, phraseIndex: 0, problem: null);
  }

  void setRound(VoiceRound round) {
    if (!state.isIdle) return;
    state = state.copyWith(round: round, phraseIndex: 0, problem: null);
  }

  void showPhrase(int index) {
    if (!state.isIdle || index < 0 || index >= voiceTestPhrases.length) return;
    state = state.copyWith(phraseIndex: index, problem: null);
  }

  void markAgreed() =>
      state = state.copyWith(agreed: {...state.agreed, state.speaker});

  /// Records the current phrase.
  Future<void> record() async {
    if (!state.isIdle) return;
    final run = await _open();
    if (run == null) return;
    _sound.clear();
    await _openMic(run, VoiceActivity.recording, (block) {
      if (run != _run) return;
      _sound.add(block);
      if (state.activity == VoiceActivity.recording &&
          pcmMs(_sound.length) >= _maxRecordingMs) {
        unawaited(finishRecording());
      }
    });
  }

  /// "Done": keeps the tail, saves the WAV, then recognises and scores it.
  Future<void> finishRecording() async {
    if (state.activity != VoiceActivity.recording) return;
    final run = _run;
    final doneMs = pcmMs(_sound.length);
    state = state.copyWith(activity: VoiceActivity.finishing);
    await Future<void>.delayed(tail);
    if (run != _run) return;
    await _mic.stop();
    if (run != _run) return;
    final pcm = _sound.takeBytes();
    if (pcm.isEmpty) return _stopWith(VoiceProblem.noSound);
    state = state.copyWith(activity: VoiceActivity.recognizing);

    final (speaker, round, phrase) = (state.speaker, state.round, state.phrase);
    await _store.saveRecording((
      speaker: speaker,
      round: round,
      phrase: phrase.number,
    ), pcm);
    final reading = await _recognizer?.recognize(pcm);
    if (run != _run) return;
    if (reading is! Ok<SpeechReading>) {
      _closeEngine();
      return _stopWith(VoiceProblem.engineFailed);
    }
    final SpeechReading(:phrases, :workMs, :memoryMb) = reading.value;
    final commands = _commandsIn(phrases, phrase);
    final spokenEnd = speechEndMs(pcm) ?? doneMs;
    final firstCard = phrases
        .where((p) => _commandOf(p, phrase) != null)
        .firstOrNull;
    // The earlier of the two ends, so the delay is never made to look better.
    final end = spokenEnd < doneMs ? spokenEnd : doneMs;
    await _keep(
      PhraseResult(
        speaker: speaker,
        round: round,
        phrase: phrase.number,
        score: scorePhrase(phrase.expected, commands),
        heard: _textOf(phrases),
        commands: commands,
        delayMs: firstCard == null
            ? null
            : (firstCard.readyMs - end).clamp(0, 1 << 30),
        workMs: workMs,
        audioMs: pcmMs(pcm.length),
        memoryMb: memoryMb,
      ),
    );
    if (run == _run) state = state.copyWith(activity: VoiceActivity.idle);
  }

  /// Runs every recording still on the phone again, to check a new parser or
  /// model on the same voices. The speed measured the first time is kept:
  /// the engine is much faster on words it has already met.
  Future<void> replayAll() async {
    if (!state.isIdle || state.data.phrases.isEmpty) return;
    final run = await _open();
    if (run == null) return;
    state = state.copyWith(activity: VoiceActivity.replaying, replayed: 0);
    for (final old in state.data.phrases) {
      final pcm = await _store.readRecording((
        speaker: old.speaker,
        round: old.round,
        phrase: old.phrase,
      ));
      if (run != _run) return;
      if (pcm != null) {
        final reading = await _recognizer?.recognize(pcm);
        if (run != _run) return;
        if (reading is! Ok<SpeechReading>) {
          _closeEngine();
          return _stopWith(VoiceProblem.engineFailed);
        }
        final phrase = voiceTestPhrases[old.phrase - 1];
        final commands = _commandsIn(reading.value.phrases, phrase);
        await _keep(
          old.copyWith(
            score: scorePhrase(phrase.expected, commands),
            heard: _textOf(reading.value.phrases),
            commands: commands,
          ),
        );
        if (run != _run) return;
      }
      state = state.copyWith(replayed: state.replayed + 1);
    }
    state = state.copyWith(activity: VoiceActivity.idle);
  }

  /// Listens to the microphone without recording. With [talk], the cards are
  /// counted as false ones and kept in the results.
  Future<void> listen({bool talk = false}) async {
    if (!state.isIdle) return;
    final run = await _open();
    if (run == null) return;
    final recognizer = _recognizer!..restart();
    _liveBlocks = 0;
    _cardUntilMs = 0;
    _cancelled = false;
    state = state.copyWith(
      liveText: '',
      liveParse: null,
      liveDelayMs: null,
      liveCards: 0,
      liveSeconds: 0,
    );
    await _openMic(
      run,
      talk ? VoiceActivity.talking : VoiceActivity.listening,
      (block) {
        if (run != _run) return;
        recognizer.addBlock(block);
        _liveBlocks++;
        final seconds = _liveBlocks * VoiceAudio.blockMs ~/ 1000;
        if (seconds != state.liveSeconds) {
          state = state.copyWith(liveSeconds: seconds);
        }
      },
    );
  }

  /// Stops whatever is going on. A recording in progress is thrown away; a
  /// talk in progress is counted.
  Future<void> stop() async {
    final wasTalking = state.activity == VoiceActivity.talking;
    _run++;
    state = state.copyWith(activity: VoiceActivity.idle);
    _sound.clear();
    await _mic.stop();
    if (!ref.mounted || !wasTalking || _liveBlocks == 0) return;
    await _save(
      state.data.copyWith(
        talks: [
          ...state.data.talks,
          TalkResult(
            audioMs: _liveBlocks * VoiceAudio.blockMs,
            falseCards: state.liveCards,
          ),
        ],
      ),
    );
  }

  Future<void> deleteRecordings() async {
    if (state.isIdle) await _store.deleteRecordings();
  }

  /// Everything about the current speaker: voice and results.
  Future<void> deleteSpeaker() async {
    if (!state.isIdle) return;
    final speaker = state.speaker;
    await _store.deleteRecordings(speaker: speaker);
    if (!ref.mounted) return;
    state = state.copyWith(agreed: {...state.agreed}..remove(speaker));
    await _save(
      state.data.copyWith(
        phrases: [
          for (final r in state.data.phrases)
            if (r.speaker != speaker) r,
        ],
      ),
    );
  }

  /// Loads the engine if needed. Returns the run to go on with, or null when
  /// it failed or was dropped.
  Future<int?> _open() async {
    final model = ref.read(voiceModelProvider);
    if (model is! VoiceModelReady) return null;
    final run = ++_run;
    state = state.copyWith(activity: VoiceActivity.loading, problem: null);
    if (_recognizer != null) return run;
    final recognizer = _recognizer = ref.read(
      speechRecognizerFactoryProvider,
    )();
    _updates = recognizer.updates.listen(
      _onUpdate,
      onError: (Object _) {
        _closeEngine();
        if (state.isLive) {
          // Keep what the talk counted, then say why it stopped.
          unawaited(
            stop().then((_) {
              if (ref.mounted) _stopWith(VoiceProblem.engineFailed);
            }),
          );
        }
      },
    );
    final loaded = await recognizer.load(model.path);
    if (loaded is Err) {
      _closeEngine();
      if (run == _run) _stopWith(VoiceProblem.engineFailed);
      return null;
    }
    return run == _run ? run : null;
  }

  Future<void> _openMic(
    int run,
    VoiceActivity activity,
    void Function(Uint8List) onBlock,
  ) async {
    final started = await _mic.start(onBlock);
    if (run != _run) {
      // Dropped while the permission dialog was open.
      if (!ref.mounted || state.isIdle) await _mic.stop();
      return;
    }
    switch (started) {
      case MicStart.ok:
        state = state.copyWith(activity: activity);
      case MicStart.denied:
        _stopWith(VoiceProblem.micDenied);
      case MicStart.noSound:
        _stopWith(VoiceProblem.noSound);
    }
  }

  void _onUpdate(SpeechUpdate update) {
    if (!state.isLive) return;
    if (_cancelled) {
      if (update.isFinal) _cancelled = false;
      return;
    }
    final cardShowing = update.audioMs < _cardUntilMs;
    final parse = parseVoiceCommand(update.text, cardShowing: cardShowing);
    final cancels = parse is VoiceHeard && parse.command is CancelVoiceCommand;
    state = state.copyWith(liveText: update.text);
    // "annuler" does not wait for the end of the phrase.
    if (!update.isFinal && !cancels) return;
    final isCard = parse is VoiceHeard && !cancels;
    if (cancels) {
      _cardUntilMs = 0;
      _cancelled = !update.isFinal;
    }
    if (isCard) _cardUntilMs = update.readyMs + _cardMs;
    state = state.copyWith(
      liveParse: parse,
      liveDelayMs: parse is VoiceHeard
          ? (update.readyMs - update.speechEndMs).clamp(0, 1 << 30)
          : null,
      liveCards: state.liveCards + (isCard ? 1 : 0),
    );
  }

  static VoiceCommand? _commandOf(
    SpeechUpdate update,
    VoiceTestPhrase phrase,
  ) =>
      switch (parseVoiceCommand(update.text, cardShowing: phrase.cardShowing)) {
        VoiceHeard(:final command) => command,
        VoiceNothing() || VoiceUnclear() => null,
      };

  static List<VoiceCommand> _commandsIn(
    List<SpeechUpdate> phrases,
    VoiceTestPhrase phrase,
  ) => [for (final p in phrases) ?_commandOf(p, phrase)];

  static String _textOf(List<SpeechUpdate> phrases) =>
      phrases.map((p) => p.text).join(' / ');

  /// Keeps [result] in place of an older one for the same phrase.
  Future<void> _keep(PhraseResult result) {
    bool same(PhraseResult r) =>
        r.speaker == result.speaker &&
        r.round == result.round &&
        r.phrase == result.phrase;
    final old = state.data.phrases;
    return _save(
      state.data.copyWith(
        phrases: old.any(same)
            ? [for (final r in old) same(r) ? result : r]
            : [...old, result],
      ),
    );
  }

  Future<void> _save(VoiceTestData data) async {
    state = state.copyWith(data: data);
    await _store.save(data);
  }

  void _stopWith(VoiceProblem problem) {
    _run++;
    unawaited(_mic.stop());
    state = state.copyWith(activity: VoiceActivity.idle, problem: problem);
  }

  void _closeEngine() {
    unawaited(_updates?.cancel());
    _updates = null;
    unawaited(_recognizer?.dispose());
    _recognizer = null;
  }
}
