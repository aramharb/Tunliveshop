import 'package:souk_live/features/voice/domain/voice_model.dart';

/// Downloads, checks, installs and deletes the speech model (ADR 0019).
abstract interface class VoiceModelStore {
  /// What is on the phone now: ready, or missing with the part kept.
  Future<VoiceModelState> check();

  /// Downloads and installs the model, going on from a kept part. It ends
  /// with [VoiceModelReady], or [VoiceModelMissing] after a problem or
  /// [cancel].
  Stream<VoiceModelState> install();

  /// Stops the download. The part already received is kept for later.
  void cancel();

  /// Removes the model and any part of it.
  Future<VoiceModelState> delete();

  /// Whether a download would use mobile data.
  Future<bool> onMobileData();
}
