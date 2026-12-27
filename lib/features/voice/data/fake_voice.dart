import 'dart:async';
import 'dart:typed_data';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/data/voice_model_store.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';

/// Hears a fixed text instead of listening. For tests, and for looking at the
/// screen where the engine cannot run; its results mean nothing.
class FakeSpeechRecognizer implements SpeechRecognizer {
  FakeSpeechRecognizer({this.loads = true});

  bool loads;

  /// What the next recordings contain, one text each; then [usualText].
  final List<String> nextTexts = [];
  static const String usualText =
      'code vingt-cinq prix quinze dinars quantité trois';

  /// Makes the next recording crash the recogniser.
  bool crashes = false;
  bool disposed = false;

  final _updates = StreamController<SpeechUpdate>.broadcast();
  int _audioMs = 0;

  @override
  Stream<SpeechUpdate> get updates => _updates.stream;

  @override
  Future<Result<void>> load(String modelPath) async =>
      loads ? const Ok(null) : const Err(StreamFailure('voice'));

  @override
  void restart() => _audioMs = 0;

  @override
  void addBlock(Uint8List pcm) => _audioMs += pcmMs(pcm.length);

  /// Pretends [text] was just heard live.
  void hear(String text, {bool isFinal = true}) =>
      _updates.add(_update(text, _audioMs, isFinal: isFinal));

  /// Pretends the recogniser crashed while listening.
  void crash() => _updates.addError(const StreamFailure('voice'));

  @override
  Future<Result<SpeechReading>> recognize(Uint8List pcm) async {
    if (crashes) return const Err(StreamFailure('voice'));
    final text = nextTexts.isEmpty ? usualText : nextTexts.removeAt(0);
    final audioMs = pcmMs(pcm.length);
    return Ok(
      SpeechReading(
        phrases: [if (text.isNotEmpty) _update(text, audioMs)],
        workMs: audioMs ~/ 10,
        memoryMb: 100,
      ),
    );
  }

  SpeechUpdate _update(String text, int audioMs, {bool isFinal = true}) =>
      SpeechUpdate(
        text: text,
        isFinal: isFinal,
        audioMs: audioMs,
        readyMs: audioMs,
        speechEndMs: audioMs > 900 ? audioMs - 900 : 0,
      );

  @override
  Future<void> dispose() async {
    disposed = true;
    await _updates.close();
  }
}

/// A microphone that hears silence.
class FakeVoiceMic implements VoiceMic {
  MicStart answer = MicStart.ok;
  void Function(Uint8List block)? _onBlock;

  bool get isOpen => _onBlock != null;

  @override
  Future<MicStart> start(void Function(Uint8List block) onBlock) async {
    if (answer == MicStart.ok) _onBlock = onBlock;
    return answer;
  }

  /// Gives [ms] of silence at once.
  void feed(int ms) {
    for (var i = 0; i < ms ~/ VoiceAudio.blockMs; i++) {
      _onBlock?.call(Uint8List(VoiceAudio.blockBytes));
    }
  }

  @override
  Future<void> stop() async => _onBlock = null;
}

/// A model that needs no download, unless [state] says otherwise.
class FakeVoiceModelStore implements VoiceModelStore {
  FakeVoiceModelStore({this.state = const VoiceModelState.ready('fake')});

  VoiceModelState state;
  bool mobileData = false;
  bool cancelled = false;

  /// The steps of the next [install].
  List<VoiceModelState> steps = const [
    VoiceModelState.downloading(0),
    VoiceModelState.installing(),
    VoiceModelState.ready('fake'),
  ];

  @override
  Future<VoiceModelState> check() async => state;

  @override
  Stream<VoiceModelState> install() async* {
    for (final step in steps) {
      yield state = step;
    }
  }

  @override
  void cancel() => cancelled = true;

  @override
  Future<VoiceModelState> delete() async =>
      state = const VoiceModelState.missing();

  @override
  Future<bool> onMobileData() async => mobileData;
}

/// Keeps the test in memory.
class FakeVoiceTestStore implements VoiceTestStore {
  VoiceTestData data = const VoiceTestData();
  final Map<RecordingKey, Uint8List> recordings = {};

  @override
  Future<VoiceTestData> load() async => data;

  @override
  Future<void> save(VoiceTestData data) async => this.data = data;

  @override
  Future<void> saveRecording(RecordingKey key, Uint8List pcm) async =>
      recordings[key] = pcm;

  @override
  Future<Uint8List?> readRecording(RecordingKey key) async => recordings[key];

  @override
  Future<void> deleteRecordings({int? speaker}) async => recordings.removeWhere(
    (key, _) => speaker == null || key.speaker == speaker,
  );
}
