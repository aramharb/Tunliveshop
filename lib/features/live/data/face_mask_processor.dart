import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/domain/face_mask.dart';

/// The face mask of one camera (scope 18.4, ADR 0020).
abstract interface class FaceMask {
  ValueListenable<FaceMaskState> get state;

  /// Given to the camera track when it is created, on or off, so it is in
  /// place before the first picture. Null where there is no camera.
  TrackProcessor<VideoProcessorOptions>? get processor;

  /// True when the camera was closed because the mask could not run. The
  /// camera must be opened again to get a picture back.
  bool get blocked;

  /// Why the mask stopped, in a few words, while [state] is
  /// [FaceMaskState.failed]; shown to the seller so a phone test tells what
  /// broke. Null otherwise.
  String? get failure;

  /// Never throws: a mask that cannot start closes the picture. Turning it
  /// on again also tries again after it stopped.
  Future<void> setOn({required bool on});
}

/// The mask on the phone, over channel `souk_live/face_mask` (the other side
/// is `FaceMaskPlugin.kt`; change both together).
class FaceMaskProcessor extends TrackProcessor<VideoProcessorOptions>
    implements FaceMask {
  FaceMaskProcessor({this._on = false}) {
    _refresh();
  }

  @visibleForTesting
  static const channel = MethodChannel('souk_live/face_mask');

  /// The masks on a camera now, by id. The channel has one handler for all.
  static final Map<String, FaceMaskProcessor> _attachedToCamera = {};

  static Future<void> _opening = Future.value();

  static bool get _available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Whether this phone can run the mask.
  static Future<bool> isSupported() async {
    if (!_available) return false;
    try {
      return await channel.invokeMethod<bool>('isSupported') ?? false;
    } on Object catch (error) {
      appLogger.w('Face mask support unknown', error: error);
      return false;
    }
  }

  /// Opens a camera with [open], one at a time and after closing any other.
  ///
  /// When a camera is already open, flutter_webrtc hands out a second track
  /// on the same source, and a processor on that track never sees a picture:
  /// the mask would be on and the face visible.
  static Future<LocalVideoTrack> openAlone(
    Future<LocalVideoTrack> Function() open,
  ) {
    final result = _opening.then((_) async {
      for (final other in _attachedToCamera.values.toList()) {
        await other._options?.track.stop();
        await other.destroy();
      }
      return open();
    });
    _opening = result.then((_) {}, onError: (_) {});
    return result;
  }

  static Future<void> _onCall(MethodCall call) async {
    if (call.method != 'state') return;
    final args = call.arguments as Map<Object?, Object?>;
    final mask = _attachedToCamera[args['id']];
    if (mask == null) return;
    mask._native = FaceMaskState.fromWire(args['state']);
    final reason = args['reason'];
    mask._nativeFailure = reason is String ? reason : null;
    mask._refresh();
  }

  final String _id = Track.uuid.v4();
  final ValueNotifier<FaceMaskState> _state = ValueNotifier(FaceMaskState.off);
  bool _on;
  bool _attached = false;
  bool _blocked = false;
  VideoProcessorOptions? _options;

  /// The last word from the native side, which only reports changes.
  FaceMaskState? _native;
  String? _nativeFailure;

  /// Why the mask could not be put on the camera, on this side.
  String? _attachFailure;

  @override
  String get name => 'face-mask';

  /// The native side changes the pictures of the camera track itself.
  @override
  get processedTrack => null;

  @override
  ValueListenable<FaceMaskState> get state => _state;

  @override
  TrackProcessor<VideoProcessorOptions> get processor => this;

  @override
  bool get blocked => _blocked;

  @override
  String? get failure => _state.value != FaceMaskState.failed
      ? null
      : _blocked
      ? _attachFailure
      : _nativeFailure ?? 'unknown';

  void _refresh() {
    final native = _native;
    _state.value = !_on
        ? FaceMaskState.off
        : _blocked
        ? FaceMaskState.failed
        : native == null || native == FaceMaskState.off
        ? FaceMaskState.starting
        : native;
  }

  @override
  Future<void> init(VideoProcessorOptions options) => _newCamera(options);

  /// LiveKit 2.15 only logs an error from here and then sends the new track
  /// as it is, so a failure must close the track here and never throw. The
  /// track is also stopped, because `LocalTrack.unmute` enables it again
  /// right after.
  @override
  Future<void> restart(VideoProcessorOptions options) async {
    await _newCamera(options);
    if (!_blocked) return;
    try {
      await options.track.stop();
    } on Object catch (error) {
      appLogger.w('Camera did not stop', error: error);
    }
  }

  Future<void> _newCamera(VideoProcessorOptions options) async {
    _options = options;
    _attached = false;
    _blocked = false;
    _attachedToCamera[_id] = this;
    await _attach(options);
    _refresh();
  }

  Future<void> _attach(VideoProcessorOptions options) async {
    try {
      if (!_available) throw UnsupportedError('Face mask: Android only');
      channel.setMethodCallHandler(_onCall);
      await channel.invokeMethod<void>('attach', {
        'id': _id,
        'trackId': options.track.id,
        'on': _on,
      });
      if (identical(_options, options)) _attached = true;
    } on Object catch (error) {
      _failed(options, error);
    }
  }

  /// The mask is not on [options]' track: no picture if it was wanted.
  void _failed(VideoProcessorOptions options, Object error) {
    appLogger.w('Face mask not running', error: error);
    if (!_on) return;
    options.track.enabled = false;
    if (!identical(_options, options)) return;
    _blocked = true;
    _attachFailure = describeFailure(error);
  }

  @override
  Future<void> setOn({required bool on}) async {
    _on = on;
    _refresh();
    final options = _options;
    if (options == null) return;
    if (_attached) {
      try {
        await channel.invokeMethod<void>('setOn', {'id': _id, 'on': on});
      } on Object catch (error) {
        _failed(options, error);
      }
    } else if (on) {
      await _attach(options);
    }
    _refresh();
  }

  @override
  Future<void> destroy() async {
    if (_attachedToCamera.remove(_id) == null) return;
    _options = null;
    _attached = false;
    _blocked = false;
    _native = null;
    _nativeFailure = null;
    _refresh();
    if (!_available) return;
    try {
      await channel.invokeMethod<void>('detach', {'id': _id});
    } on Object catch (error) {
      appLogger.w('Face mask did not detach', error: error);
    }
  }

  @override
  Future<void> onPublish(Room room) async {}

  @override
  Future<void> onUnpublish() async {}
}

/// Opening a published, masked camera again.
extension MaskedCamera on LocalVideoTrack {
  /// Use this instead of [unmute], which enables the picture even when the
  /// mask could not be put on the new camera track.
  Future<void> reopenMasked(FaceMask mask) async {
    await restartTrack();
    await showMasked(mask);
  }

  /// Unmutes a camera that is already running, unless the mask failed.
  Future<void> showMasked(FaceMask mask) async {
    if (muted && !mask.blocked) await unmute(stopOnMute: false);
  }
}

/// Mock mode and tests without a camera: masks at once, and plays any state.
class FakeFaceMask implements FaceMask {
  FakeFaceMask({bool on = false})
    : _state = ValueNotifier(on ? FaceMaskState.masked : FaceMaskState.off);

  final ValueNotifier<FaceMaskState> _state;
  String? _failure;

  /// Plays [state], with [failure] as the reason when it is
  /// [FaceMaskState.failed]. Tests call this.
  void simulate(FaceMaskState state, {String? failure}) {
    _failure = failure;
    _state.value = state;
  }

  @override
  ValueListenable<FaceMaskState> get state => _state;

  @override
  TrackProcessor<VideoProcessorOptions>? get processor => null;

  @override
  bool get blocked => false;

  @override
  String? get failure =>
      _state.value == FaceMaskState.failed ? _failure ?? 'unknown' : null;

  /// How many times the mask was turned on, a try again included.
  int turnedOn = 0;

  @override
  Future<void> setOn({required bool on}) async {
    if (on) turnedOn++;
    _failure = null;
    _state.value = on ? FaceMaskState.masked : FaceMaskState.off;
  }
}

/// A short reason for the seller's screen: the error's type and the first
/// line of its message.
String describeFailure(Object error) {
  if (error is PlatformException) {
    final message = error.message;
    return message == null ? error.code : '${error.code}: $message';
  }
  final line = error.toString().split('\n').first;
  return line.length <= 120 ? line : line.substring(0, 120);
}
