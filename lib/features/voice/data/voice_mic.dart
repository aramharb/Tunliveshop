import 'dart:async';

import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';

enum MicStart {
  ok,

  /// The person refused the microphone.
  denied,

  /// The microphone opened but gave no sound within 3 seconds.
  noSound,
}

/// The phone's microphone as blocks of 100 ms (16 kHz, mono, 16-bit).
abstract interface class VoiceMic {
  Future<MicStart> start(void Function(Uint8List block) onBlock);
  Future<void> stop();
}

/// The LiveKit microphone track with no room (ADR 0019): the same sound path
/// as in a live, and nothing is sent anywhere.
class LiveKitVoiceMic implements VoiceMic {
  /// The LiveKit plugin's own channel. With no room, stopping the track leaves
  /// the phone's recorder open (seen on Android with livekit_client 2.15.0),
  /// and the package keeps the call that closes it private.
  static const MethodChannel _liveKit = MethodChannel('livekit_client');

  LocalAudioTrack? _track;
  CancelListenFunc? _removeRenderer;

  @override
  Future<MicStart> start(void Function(Uint8List block) onBlock) async {
    await stop();
    try {
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) return MicStart.denied;

      final track = _track = await LocalAudioTrack.create();
      final blocks = PcmBlocks();
      final firstFrame = Completer<bool>();
      _removeRenderer = track.addAudioRenderer(
        options: const AudioRendererOptions(sampleRate: VoiceAudio.sampleRate),
        onFrame: (frame) {
          if (!firstFrame.isCompleted) firstFrame.complete(true);
          blocks.add(frame.data).forEach(onBlock);
        },
      );
      await track.start();
      final sound = await firstFrame.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      if (!sound) {
        await stop();
        return MicStart.noSound;
      }
      await WakelockPlus.enable();
      return MicStart.ok;
    } on Object catch (error) {
      appLogger.w('Voice microphone failed', error: error);
      await stop();
      return MicStart.noSound;
    }
  }

  @override
  Future<void> stop() async {
    final track = _track;
    if (track == null) return;
    _track = null;
    try {
      await _removeRenderer?.call();
      _removeRenderer = null;
      await track.stop();
      await track.dispose();
      await WakelockPlus.disable();
    } on Object catch (error) {
      appLogger.w('Voice microphone did not stop cleanly', error: error);
    }
    // On its own, so the microphone closes even when a step above failed.
    try {
      await _liveKit.invokeMethod<void>('stopLocalRecording');
    } on Object catch (error) {
      appLogger.w('Voice microphone may still be open', error: error);
    }
  }
}
