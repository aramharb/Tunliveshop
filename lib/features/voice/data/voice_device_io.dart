import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'package:souk_live/features/voice/data/sherpa_speech_recognizer.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_mic.dart';
import 'package:souk_live/features/voice/data/voice_model_store.dart';
import 'package:souk_live/features/voice/data/voice_model_store_io.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';
import 'package:souk_live/features/voice/data/voice_test_store_io.dart';

/// The real engine, microphone and files of the phone.
const bool voiceEngineAvailable = true;

SpeechRecognizer createSpeechRecognizer() => SherpaSpeechRecognizer();

VoiceMic createVoiceMic() => LiveKitVoiceMic();

VoiceModelStore createVoiceModelStore() => VoiceModelStoreIo(
  root: () async =>
      Directory('${(await getApplicationSupportDirectory()).path}/voice'),
  mobileData: () async {
    final links = await Connectivity().checkConnectivity();
    return links.contains(ConnectivityResult.mobile);
  },
);

/// Android leaves this folder out of phone backups in voice test builds
/// (`android/app/src/voiceTest`). iOS has no such rule for the support
/// folder, so there the recordings go to the cache folder, which is never
/// backed up.
VoiceTestStore createVoiceTestStore() => VoiceTestStoreIo(
  root: () async {
    final base = Platform.isIOS
        ? await getApplicationCacheDirectory()
        : await getApplicationSupportDirectory();
    return Directory('${base.path}/voice_test');
  },
);
