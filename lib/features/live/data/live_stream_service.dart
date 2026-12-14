import 'dart:async';

import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';

/// Wraps one LiveKit [Room]. One instance per live screen (rule FE-10).
abstract interface class LiveStreamService {
  Stream<LiveConnectionState> get states;
  Room get room;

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
      ..on<RoomDisconnectedEvent>((_) => _emit(const LiveEnded()));
  }

  @override
  final Room room;

  late final EventsListener<RoomEvent> _listener;
  final StreamController<LiveConnectionState> _states =
      StreamController<LiveConnectionState>.broadcast();

  @override
  Stream<LiveConnectionState> get states => _states.stream;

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
      await room.connect(url, token);
      if (asSeller) {
        await room.localParticipant?.setCameraEnabled(true);
        await room.localParticipant?.setMicrophoneEnabled(true);
      }
      _emit(const LiveOnAir());
    } on Object catch (error, stack) {
      appLogger.e('Live join failed', error: error, stackTrace: stack);
      _emit(LiveFailed(error.toString()));
    }
  }

  @override
  Future<void> setCameraMuted({required bool muted}) async {
    final publication = room.localParticipant?.videoTrackPublications
        .where((p) => p.source == TrackSource.camera)
        .firstOrNull;
    final track = publication?.track;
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
  }
}
