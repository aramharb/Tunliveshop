import 'dart:typed_data';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';

/// Turns French speech into text on the phone. Audio is 16 kHz mono 16-bit
/// PCM (see `VoiceAudio`).
abstract interface class SpeechRecognizer {
  /// Loads the model in [modelPath]. Call it once, before anything else.
  Future<Result<void>> load(String modelPath);

  /// What is heard while blocks are added. It gives an error when the
  /// recogniser crashed; it cannot be used any more after that.
  Stream<SpeechUpdate> get updates;

  /// Forgets what was heard and starts listening from zero.
  void restart();

  /// Adds the next 100 ms of live audio.
  void addBlock(Uint8List pcm);

  /// Reads a whole recording from a clean start.
  Future<Result<SpeechReading>> recognize(Uint8List pcm);

  Future<void> dispose();
}
