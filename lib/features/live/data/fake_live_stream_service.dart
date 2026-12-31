import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/face_mask_processor.dart';
import 'package:souk_live/features/live/data/live_stream_service.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/face_mask.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';

/// Mock-mode live: no server. The seller sees their own camera locally;
/// buyers see a placeholder. The connection goes Connecting -> On air.
class FakeLiveStreamService implements LiveStreamService {
  FakeLiveStreamService({
    this.connectDelay = const Duration(milliseconds: 600),
    this.useCamera = true,
    this.frontCamera = true,
    this.faceMaskOn,
  }) : _mask = useCamera ? FaceMaskProcessor() : FakeFaceMask();

  final Duration connectDelay;

  /// Off in widget tests, where there is no camera plugin.
  final bool useCamera;

  /// The seller's saved mask choice. The camera waits for it.
  final Future<bool>? faceMaskOn;

  final FaceMask _mask;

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
  Timer? _joinTimer;
  Completer<void>? _joinDone;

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

  /// Mock mode and tests: plays a network drop or a quality change, and a
  /// face mask state where there is no camera.
  void simulate({
    LiveConnectionState? state,
    LinkQuality? quality,
    FaceMaskState? faceMask,
    String? faceMaskFailure,
  }) {
    final mask = _mask;
    if (faceMask != null && mask is FakeFaceMask) {
      mask.simulate(faceMask, failure: faceMaskFailure);
    }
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
    if (asSeller) {
      await _mask.setOn(on: await faceMaskOn ?? false);
      if (useCamera) await _onCamera(_openCamera);
    }
    // A timer that dispose cancels, so leaving before the join ends leaves
    // nothing running.
    final joined = Completer<void>();
    _joinTimer = Timer(connectDelay, joined.complete);
    _joinDone = joined;
    await joined.future;
    if (_disposed) return;
    _quality.value = LinkQuality.excellent;
    _emit(const LiveOnAir());
  }

  /// Camera changes run one after the other, so none is left open.
  Future<void> _cameraWork = Future.value();

  Future<void> _onCamera(Future<void> Function() work) =>
      _cameraWork = _cameraWork.then((_) async {
        try {
          await work();
        } on Object catch (error) {
          appLogger.w('Camera change failed', error: error);
        }
      });

  /// The camera is never published here, and LiveKit restarts only a
  /// published track: every change closes this one and opens a new one.
  Future<void> _applyCamera() async {
    await _closeCamera();
    if (!cameraMuted) await _openCamera();
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    if (!_disposed) _video.value = null;
    await camera?.stop();
    await camera?.dispose();
  }

  Future<void> _openCamera() async {
    if (_disposed) return;
    try {
      if (!await ensureCameraAndMic()) return;
      final track = await FaceMaskProcessor.openAlone(
        () => LocalVideoTrack.createCameraTrack(
          CameraCaptureOptions(
            cameraPosition: frontCamera
                ? CameraPosition.front
                : CameraPosition.back,
            processor: _mask.processor,
          ),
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
    if (muted == cameraMuted) return;
    cameraMuted = muted;
    if (useCamera) await _onCamera(_applyCamera);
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
    if (useCamera) await _onCamera(_applyCamera);
  }

  @override
  ValueListenable<FaceMaskState> get faceMask => _mask.state;

  @override
  Future<void> setFaceMask({required bool on}) async {
    final wasBlocked = _mask.blocked;
    await _mask.setOn(on: on);
    if (wasBlocked) await _onCamera(_applyCamera);
  }

  @override
  String? get faceMaskFailure => _mask.failure;

  @override
  Future<void> sendEvent(String topic, List<int> payload) async {}

  @override
  Future<void> dispose() async {
    _disposed = true;
    _joinTimer?.cancel();
    final joining = _joinDone;
    if (joining != null && !joining.isCompleted) joining.complete();
    _video.value = null;
    await _onCamera(_closeCamera);
    await _states.close();
    await _events.close();
    _video.dispose();
    _quality.dispose();
  }
}
