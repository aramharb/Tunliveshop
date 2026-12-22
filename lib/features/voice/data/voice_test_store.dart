import 'dart:typed_data';

import 'package:souk_live/features/voice/domain/voice_test_result.dart';

/// Which recording: one phrase by one speaker in one round.
typedef RecordingKey = ({int speaker, VoiceRound round, int phrase});

/// Keeps the test on this phone only. Voices are personal data (ADR 0019):
/// recordings are never sent and can be deleted at any time.
abstract interface class VoiceTestStore {
  Future<VoiceTestData> load();
  Future<void> save(VoiceTestData data);

  Future<void> saveRecording(RecordingKey key, Uint8List pcm);

  /// The sound of a recording, or null when it was deleted.
  Future<Uint8List?> readRecording(RecordingKey key);

  /// Deletes the recordings of [speaker], or of everybody.
  Future<void> deleteRecordings({int? speaker});
}
