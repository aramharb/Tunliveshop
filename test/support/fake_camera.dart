import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// The fake sender needs WebRTC's own types, which livekit_client uses but
// does not export.
// ignore: depend_on_referenced_packages
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

import 'package:souk_live/features/live/data/face_mask_processor.dart';

/// Plays the native side of the camera and of the face mask. Every call is
/// kept in [log], in order.
class FakeCamera {
  FakeCamera() {
    _messenger
      ..setMockMethodCallHandler(_webrtc, _onWebRtc)
      ..setMockMethodCallHandler(FaceMaskProcessor.channel, _onMask);
    addTearDown(() {
      _messenger
        ..setMockMethodCallHandler(_webrtc, null)
        ..setMockMethodCallHandler(FaceMaskProcessor.channel, null);
    });
  }

  static const _webrtc = MethodChannel('FlutterWebRTC.Method');

  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final List<String> log = [];
  final List<Map<Object?, Object?>> attached = [];

  /// The mask cannot be put on a camera.
  bool attachFails = false;
  bool supported = true;
  int _tracks = 0;

  /// The camera pictures that can be seen now, by track id.
  final Map<String, bool> visible = {};

  Future<Object?> _onWebRtc(MethodCall call) async {
    switch (call.method) {
      case 'getUserMedia':
        final id = 'cam${++_tracks}';
        log.add('open $id');
        visible[id] = true;
        return {
          'streamId': 'stream$_tracks',
          'audioTracks': <Object?>[],
          'videoTracks': [
            {'id': id, 'label': id, 'kind': 'video', 'enabled': true},
          ],
        };
      case 'mediaStreamTrackSetEnable':
        final args = call.arguments as Map<Object?, Object?>;
        final id = args['trackId']! as String;
        // Like the phone: a closed track cannot be shown again.
        if (visible.containsKey(id)) visible[id] = args['enabled']! as bool;
      case 'trackDispose':
        final args = call.arguments as Map<Object?, Object?>;
        if (visible.remove(args['trackId']) != null) {
          log.add('close ${args['trackId']}');
        }
    }
    return null;
  }

  Future<Object?> _onMask(MethodCall call) async {
    if (call.method == 'isSupported') return supported;
    final args = call.arguments as Map<Object?, Object?>;
    log.add(
      '${call.method}'
      '${args['trackId'] == null ? '' : ' ${args['trackId']}'}'
      '${args['on'] == null ? '' : ' ${args['on']}'}',
    );
    if (call.method == 'attach') {
      if (attachFails) throw PlatformException(code: 'no-track');
      attached.add(args);
    }
    return null;
  }

  /// The native side reports [state] for the mask [id], with the [reason]
  /// it stopped.
  Future<void> report(Object? id, String state, {String? reason}) =>
      _messenger.handlePlatformMessage(
        FaceMaskProcessor.channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('state', {'id': id, 'state': state, 'reason': reason}),
        ),
        (_) {},
      );
}

/// Makes a track count as published, so LiveKit can restart it.
class FakeTransceiver extends Fake implements rtc.RTCRtpTransceiver {
  @override
  final FakeSender sender = FakeSender();
}

class FakeSender extends Fake implements rtc.RTCRtpSender {
  final List<String?> sent = [];

  @override
  Future<void> replaceTrack(rtc.MediaStreamTrack? track) async =>
      sent.add(track?.id);
}
