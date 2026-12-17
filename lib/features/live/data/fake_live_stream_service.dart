import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/live_stream_service.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';

/// Mock-mode live: no server. The seller sees their own camera locally;
/// buyers see a placeholder. The connection goes Connecting -> On air.
class FakeLiveStreamService implements LiveStreamService {
  FakeLiveStreamService({
    this.connectDelay = const Duration(milliseconds: 600),
    this.useCamera = true,
    this.frontCamera = true,
  });

  final Duration connectDelay;

  /// Off in widget tests, where there is no camera plugin.
  final bool useCamera;

  final StreamController<LiveConnectionState> _states =
      StreamController<LiveConnectionState>.broadcast();
  final ValueNotifier<VideoTrack?> _video = ValueNotifier(null);
  final ValueNotifier<LinkQuality> _quality = ValueNotifier(
    LinkQuality.unknown,
  );
  final StreamController<LiveEvent> _events =
      StreamController<LiveEvent>.broadcast();
  LocalVideoTrack? _camera;
  bool _onAir = false;

  /// Last mute calls, so tests can see what reached the stream.
  bool cameraMuted = false;
  bool micMuted = false;
  bool frontCamera;
  bool _disposed = false;

  @override
  Stream<LiveConnectionState> get states => _states.stream;

  @override
  ValueListenable<VideoTrack?> get video => _video;

  @override
  ValueListenable<LinkQuality> get quality => _quality;

  @override
  Stream<LiveEvent> get events => _events.stream;

  /// Mock mode and tests: an event from the data channel. Lost while the
  /// connection is down, like on a real network.
  void deliver(LiveEvent event) {
    if (_onAir && !_events.isClosed) _events.add(event);
  }

  /// Mock mode and tests: plays a network drop or a quality change.
  void simulate({LiveConnectionState? state, LinkQuality? quality}) {
    if (state != null) _emit(state);
    if (quality != null && !_disposed) _quality.value = quality;
  }

  void _emit(LiveConnectionState state) {
    _onAir = state is LiveOnAir;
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
    _quality.value = LinkQuality.excellent;
    _emit(const LiveOnAir());
  }

  Future<void> _openCamera() async {
    try {
      if (!await ensureCameraAndMic()) return;
      final track = await LocalVideoTrack.createCameraTrack(
        CameraCaptureOptions(
          cameraPosition: frontCamera
              ? CameraPosition.front
              : CameraPosition.back,
        ),
      );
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
    cameraMuted = muted;
    final camera = _camera;
    if (camera == null) return;
    if (muted) {
      await camera.mute();
    } else {
      await camera.unmute();
    }
  }

  @override
  Future<void> setMicMuted({required bool muted}) async => micMuted = muted;

  /// Last sound call from a buyer's phone.
  bool soundMuted = false;

  @override
  Future<void> setSoundMuted({required bool muted}) async => soundMuted = muted;

  @override
  Future<void> switchCamera({required bool toFront}) async {
    frontCamera = toFront;
    await _camera?.setCameraPosition(
      toFront ? CameraPosition.front : CameraPosition.back,
    );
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
    await _events.close();
    _video.dispose();
    _quality.dispose();
  }
}
