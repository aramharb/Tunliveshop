import 'package:souk_live/features/voice/data/fake_voice.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/data/voice_model_store.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';

/// No voice recognition on the web (ADR 0019): the browser build compiles
/// without the engine.
const bool voiceEngineAvailable = false;

SpeechRecognizer createSpeechRecognizer() => FakeSpeechRecognizer();
VoiceMic createVoiceMic() => FakeVoiceMic();
VoiceModelStore createVoiceModelStore() => FakeVoiceModelStore();
VoiceTestStore createVoiceTestStore() => FakeVoiceTestStore();
