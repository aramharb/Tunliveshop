import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/features/voice/data/fake_voice.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_device_stub.dart'
    if (dart.library.io) 'package:souk_live/features/voice/data/voice_device_io.dart'
    as device;
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/data/voice_model_store.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';

part 'voice_providers.g.dart';

/// Whether speech is really recognised. The voice test build runs in mock
/// mode (no keys) but with the real engine, so this does not follow
/// `APP_MODE`: `--dart-define=VOICE_ENGINE=fake` asks for the fake one.
@Riverpod(keepAlive: true)
bool realVoiceEngine(Ref ref) =>
    device.voiceEngineAvailable &&
    const String.fromEnvironment('VOICE_ENGINE') != 'fake';

/// Makes a recogniser; the one who asks for it disposes it.
@riverpod
SpeechRecognizer Function() speechRecognizerFactory(Ref ref) =>
    ref.watch(realVoiceEngineProvider)
    ? device.createSpeechRecognizer
    : FakeSpeechRecognizer.new;

@riverpod
VoiceMic voiceMic(Ref ref) => ref.watch(realVoiceEngineProvider)
    ? device.createVoiceMic()
    : FakeVoiceMic();

@riverpod
VoiceModelStore voiceModelStore(Ref ref) => ref.watch(realVoiceEngineProvider)
    ? device.createVoiceModelStore()
    : FakeVoiceModelStore();

@riverpod
VoiceTestStore voiceTestStore(Ref ref) => ref.watch(realVoiceEngineProvider)
    ? device.createVoiceTestStore()
    : FakeVoiceTestStore();

/// The one-time download of the speech model.
@riverpod
class VoiceModel extends _$VoiceModel {
  @override
  VoiceModelState build() {
    final store = ref.watch(voiceModelStoreProvider);
    ref.onDispose(store.cancel);
    unawaited(
      store.check().then((found) {
        if (ref.mounted) state = found;
      }),
    );
    return const VoiceModelState.checking();
  }

  /// Call it only after the person agreed to the size.
  Future<void> download() async {
    if (state is! VoiceModelMissing) return;
    await for (final step in ref.read(voiceModelStoreProvider).install()) {
      if (!ref.mounted) return;
      state = step;
    }
  }

  void cancel() => ref.read(voiceModelStoreProvider).cancel();

  Future<void> delete() async {
    final left = await ref.read(voiceModelStoreProvider).delete();
    if (ref.mounted) state = left;
  }
}
