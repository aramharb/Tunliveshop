import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/live_stream_service.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';

/// Mock-mode live: no server. The seller sees their own camera locally;
/// buyers see a placeholder. The connection goes Connecting -> On air.
class FakeLiveStreamService implements LiveStreamService {
  FakeLiveStreamService({
    this.connectDelay = const Duration(milliseconds: 600),
    this.useCamera = true,
  });

  final Duration connectDelay;

  /// Off in widget tests, where there is no camera plugin.
  final bool useCamera;

  final StreamController<LiveConnectionState> _states =
      StreamController<LiveConnectionState>.broadcast();
  final ValueNotifier<VideoTrack?> _video = ValueNotifier(null);
  LocalVideoTrack? _camera;
  bool _disposed = false;

  @override
  Stream<LiveConnectionState> get states => _states.stream;

  @override
  ValueListenable<VideoTrack?> get video => _video;

  void _emit(LiveConnectionState state) {
    if (!_states.isClosed) _states.add(state);
  }

  @override
  Future<void> join({
    required String url,
    required String token,
    required bool asSeller,
  }) async {
    _emit(const LiveConnecting());
    if (asSeller && useCamera) await _openCamera();
    await Future<void>.delayed(connectDelay);
    if (_disposed) return;
    _emit(const LiveOnAir());
  }

  Future<void> _openCamera() async {
    try {
      if (!await ensureCameraAndMic()) return;
      final track = await LocalVideoTrack.createCameraTrack();
      await track.start();
      if (_disposed) {
        await track.stop();
        return;
      }
      _camera = track;
      _video.value = track;
    } on Object catch (error) {
      // No camera is fine in mock mode: the screen shows a placeholder.
      appLogger.w('Camera preview unavailable', error: error);
    }
  }

  @override
  Future<void> setCameraMuted({required bool muted}) async {
    final camera = _camera;
    if (camera == null) return;
    if (muted) {
      await camera.mute();
    } else {
      await camera.unmute();
    }
  }

  @override
  Future<void> sendEvent(String topic, List<int> payload) async {}

  @override
  Future<void> dispose() async {
    _disposed = true;
    _video.value = null;
    await _camera?.stop();
    await _camera?.dispose();
    await _states.close();
    _video.dispose();
  }
}
