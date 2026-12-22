import 'package:freezed_annotation/freezed_annotation.dart';

part 'speech_update.freezed.dart';

/// What the recogniser knows at one moment. Times are in milliseconds of
/// audio since listening started.
@freezed
abstract class SpeechUpdate with _$SpeechUpdate {
  const factory SpeechUpdate({
    /// The words of the current phrase so far.
    required String text,

    /// The phrase is over: [text] will not change any more.
    required bool isFinal,

    /// How much audio was read.
    required int audioMs,

    /// When this was known, counting the time the phone needed to compute it.
    required int readyMs,

    /// When the voice stopped, seen from the sound level.
    required int speechEndMs,
  }) = _SpeechUpdate;
}

/// Everything heard in one recording, and what it cost the phone.
@freezed
abstract class SpeechReading with _$SpeechReading {
  const factory SpeechReading({
    /// The finished phrases, in order.
    required List<SpeechUpdate> phrases,

    /// Time spent recognising.
    required int workMs,

    /// Extra memory since before the model was loaded, at its highest.
    required int memoryMb,
  }) = _SpeechReading;
}
