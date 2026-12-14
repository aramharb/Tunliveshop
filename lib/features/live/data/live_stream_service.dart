import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';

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

  /// Mute (not unpublish) the seller camera on app background (rule FE-16).
  Future<void> setCameraMuted({required bool muted});

  Future<void> sendEvent(String topic, List<int> payload);

  Future<void> dispose();
}

/// Real streaming over LiveKit (used once keys exist, Milestone 4).
class LiveKitStreamService implements LiveStreamService {
  LiveKitStreamService()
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
      })
      ..on<TrackUnsubscribedEvent>((event) {
        if (identical(event.track, _video.value)) _video.value = null;
      });
  }

  final Room room;

  late final EventsListener<RoomEvent> _listener;
  final StreamController<LiveConnectionState> _states =
      StreamController<LiveConnectionState>.broadcast();
  final ValueNotifier<VideoTrack?> _video = ValueNotifier(null);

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
    try {
      if (asSeller && !await ensureCameraAndMic()) {
        _emit(const LiveFailed('camera-permission'));
        return;
      }
      await room.connect(url, token);
      if (asSeller) {
        final local = room.localParticipant;
        await local?.setCameraEnabled(true);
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
    final track = room.localParticipant?.videoTrackPublications
        .where((p) => p.source == TrackSource.camera)
        .firstOrNull
        ?.track;
    if (track == null) return;
    if (muted) {
      await track.mute();
    } else {
      await track.unmute();
    }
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
    _video.dispose();
  }
}
