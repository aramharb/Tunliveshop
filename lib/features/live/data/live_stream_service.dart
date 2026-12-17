import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';

/// One live connection. One instance per live screen (rule FE-10).
abstract interface class LiveStreamService {
  Stream<LiveConnectionState> get states;

  /// The video to show: the seller's own camera, or the seller's stream for a
  /// buyer. Null while there is nothing to show.
  ValueListenable<VideoTrack?> get video;

  /// [token] is minted by the backend, never on the device (rule FE-18).
  Future<void> join({
    required String url,
    required String token,
    required bool asSeller,
  });

  /// This device's connection quality, shown to the seller (scope 2.6).
  ValueListenable<LinkQuality> get quality;

  /// Mute (not unpublish) the seller camera: on app background (rule FE-16)
  /// and when the seller turns the camera off.
  Future<void> setCameraMuted({required bool muted});

  /// Mute (not unpublish) the seller microphone.
  Future<void> setMicMuted({required bool muted});

  /// A buyer turns the live's sound off or on, on their own phone only.
  Future<void> setSoundMuted({required bool muted});

  /// Switches between the front and the back camera.
  Future<void> switchCamera({required bool toFront});

  Future<void> sendEvent(String topic, List<int> payload);

  /// Changes from the live's data channel, decoded (scope 4.2).
  Stream<LiveEvent> get events;

  Future<void> dispose();
}

/// Real streaming over LiveKit (used once keys exist, Milestone 4).
class LiveKitStreamService implements LiveStreamService {
  LiveKitStreamService({this.capture = defaultCapture})
    : room = Room(
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          defaultVideoPublishOptions: VideoPublishOptions(simulcast: true),
        ),
      ) {
    _listener = room.createListener()
      ..on<RoomReconnectingEvent>((_) => _emit(const LiveReconnecting()))
      ..on<RoomReconnectedEvent>((_) => _emit(const LiveOnAir()))
      ..on<RoomDisconnectedEvent>((_) => _emit(const LiveEnded()))
      ..on<TrackSubscribedEvent>((event) {
        final track = event.track;
        if (track is VideoTrack) _video.value = track;
        if (track is RemoteAudioTrack && _soundMuted) {
          unawaited(track.disable());
        }
      })
      ..on<TrackUnsubscribedEvent>((event) {
        if (identical(event.track, _video.value)) _video.value = null;
      })
      ..on<DataReceivedEvent>((event) {
        final decoded = LiveEventCodec.decode(event.topic, event.data);
        if (decoded != null && !_events.isClosed) _events.add(decoded);
      })
      ..on<ParticipantConnectionQualityUpdatedEvent>((event) {
        if (identical(event.participant, room.localParticipant)) {
          _quality.value = linkQualityOf(event.connectionQuality);
        }
      });
  }

  final Room room;

  /// The camera and starting quality the pre-live check chose (P4-06).
  /// LiveKit then adapts the quality to the network on its own.
  final CaptureChoice capture;

  late final EventsListener<RoomEvent> _listener;
  final StreamController<LiveConnectionState> _states =
      StreamController<LiveConnectionState>.broadcast();
  final ValueNotifier<VideoTrack?> _video = ValueNotifier(null);
  final ValueNotifier<LinkQuality> _quality = ValueNotifier(
    LinkQuality.unknown,
  );
  final StreamController<LiveEvent> _events =
      StreamController<LiveEvent>.broadcast();

  @override
  Stream<LiveConnectionState> get states => _states.stream;

  @override
  Stream<LiveEvent> get events => _events.stream;

  @override
  ValueListenable<VideoTrack?> get video => _video;

  @override
  ValueListenable<LinkQuality> get quality => _quality;

  void _emit(LiveConnectionState state) {
    if (!_states.isClosed) _states.add(state);
  }

  LocalVideoTrack? get _camera => room.localParticipant?.videoTrackPublications
      .where((p) => p.source == TrackSource.camera)
      .firstOrNull
      ?.track;

  @override
  Future<void> join({
    required String url,
    required String token,
    required bool asSeller,
  }) async {
    _emit(const LiveConnecting());
    try {
      if (asSeller && !await ensureCameraAndMic()) {
        _emit(const LiveFailed('camera-permission'));
        return;
      }
      await room.connect(url, token);
      if (asSeller) {
        final local = room.localParticipant;
        await local?.setCameraEnabled(
          true,
          cameraCaptureOptions: CameraCaptureOptions(
            cameraPosition: capture.front
                ? CameraPosition.front
                : CameraPosition.back,
            params: videoParametersFor(capture.preset),
          ),
        );
        await local?.setMicrophoneEnabled(true);
        _video.value = local?.videoTrackPublications
            .where((p) => p.source == TrackSource.camera)
            .firstOrNull
            ?.track;
      }
      _emit(const LiveOnAir());
    } on Object catch (error, stack) {
      appLogger.e('Live join failed', error: error, stackTrace: stack);
      _emit(LiveFailed(error.toString()));
    }
  }

  @override
  Future<void> setCameraMuted({required bool muted}) async {
    final track = _camera;
    if (track == null) return;
    if (muted) {
      await track.mute();
    } else {
      await track.unmute();
    }
  }

  @override
  Future<void> setMicMuted({required bool muted}) async {
    await room.localParticipant?.setMicrophoneEnabled(!muted);
  }

  bool _soundMuted = false;

  @override
  Future<void> setSoundMuted({required bool muted}) async {
    _soundMuted = muted;
    for (final p in room.remoteParticipants.values) {
      for (final pub in p.audioTrackPublications) {
        final track = pub.track;
        if (track == null) continue;
        await (muted ? track.disable() : track.enable());
      }
    }
  }

  @override
  Future<void> switchCamera({required bool toFront}) async {
    await _camera?.setCameraPosition(
      toFront ? CameraPosition.front : CameraPosition.back,
    );
  }

  @override
  Future<void> sendEvent(String topic, List<int> payload) async {
    await room.localParticipant?.publishData(
      payload,
      reliable: true,
      topic: topic,
    );
  }

  @override
  Future<void> dispose() async {
    await _listener.dispose();
    await room.disconnect();
    await room.dispose();
    await _states.close();
    await _events.close();
    _video.dispose();
    _quality.dispose();
  }
}

/// LiveKit's quality levels in the app's own terms.
LinkQuality linkQualityOf(ConnectionQuality quality) => switch (quality) {
  ConnectionQuality.unknown => LinkQuality.unknown,
  ConnectionQuality.lost => LinkQuality.lost,
  ConnectionQuality.poor => LinkQuality.poor,
  ConnectionQuality.good => LinkQuality.good,
  ConnectionQuality.excellent => LinkQuality.excellent,
};

/// The LiveKit capture size for a starting quality.
VideoParameters videoParametersFor(StreamPreset preset) => switch (preset) {
  StreamPreset.p720 => VideoParametersPresets.h720_169,
  StreamPreset.p540 => VideoParametersPresets.h540_169,
  StreamPreset.p360 => VideoParametersPresets.h360_169,
};
