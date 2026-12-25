import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/face_mask_processor.dart';
import 'package:souk_live/features/live/data/media_permissions.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';

/// A camera test: whether a camera opened, and its preview when there is
/// one to show, with its face mask (scope 18.4).
typedef CameraTest = ({bool works, LocalVideoTrack? preview, FaceMask? mask});

/// The preview of a check, with the face mask in place from the start.
Future<CameraTest> _openPreview({
  required bool front,
  required bool faceMaskOn,
}) async {
  final mask = FaceMaskProcessor(on: faceMaskOn);
  final track = await FaceMaskProcessor.openAlone(
    () => LocalVideoTrack.createCameraTrack(
      CameraCaptureOptions(
        cameraPosition: front ? CameraPosition.front : CameraPosition.back,
        processor: mask,
      ),
    ),
  );
  await track.start();
  return (works: true, preview: track, mask: mask);
}

/// The phone checks before a live (scope 2.5): camera, microphone and
/// network. Nothing here joins a live or sends video anywhere.
abstract interface class DeviceCheckService {
  /// Opens the [front] or back camera for a local preview, masked from the
  /// first picture when [faceMaskOn]. The caller stops the returned preview.
  Future<CameraTest> openCamera({
    required bool front,
    required bool faceMaskOn,
  });

  /// Opens the microphone and closes it again: true when it works.
  Future<bool> testMic();

  /// Whether the phone is online and how long a small request to the app's
  /// own server takes.
  Future<NetworkProbe> probeNetwork();
}

/// The real checks, with the phone's camera, microphone and network.
class DeviceCheckServiceImpl implements DeviceCheckService {
  DeviceCheckServiceImpl({required this.serverUrl, required this.anonKey});

  /// The app's own backend (Supabase). Empty until the keys exist.
  final String serverUrl;

  /// The public anon key, sent so the health check is answered.
  final String anonKey;

  @override
  Future<CameraTest> openCamera({
    required bool front,
    required bool faceMaskOn,
  }) async {
    try {
      if (!await ensureCameraAndMic()) {
        return (works: false, preview: null, mask: null);
      }
      return await _openPreview(front: front, faceMaskOn: faceMaskOn);
    } on Object catch (error) {
      appLogger.w('Camera check failed', error: error);
      return (works: false, preview: null, mask: null);
    }
  }

  @override
  Future<bool> testMic() async {
    try {
      if (!await ensureCameraAndMic()) return false;
      final track = await LocalAudioTrack.create();
      await track.start();
      await track.stop();
      return true;
    } on Object catch (error) {
      appLogger.w('Microphone check failed', error: error);
      return false;
    }
  }

  @override
  Future<NetworkProbe> probeNetwork() async {
    final links = await Connectivity().checkConnectivity();
    final online = !links.every((l) => l == ConnectivityResult.none);
    if (!online || serverUrl.isEmpty) return (online: online, roundTrip: null);
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        // Any answer means the server was reached; only the time counts.
        validateStatus: (_) => true,
      ),
    );
    final watch = Stopwatch()..start();
    try {
      await dio.get<void>(
        '$serverUrl/auth/v1/health',
        options: Options(headers: {'apikey': anonKey}),
      );
      return (online: true, roundTrip: watch.elapsed);
    } on DioException catch (error) {
      appLogger.w('Network check failed', error: error);
      return (online: true, roundTrip: null);
    } finally {
      dio.close();
    }
  }
}

/// Mock mode and tests: a camera, a microphone and a good network unless
/// told otherwise. [useCamera] opens the real camera for the preview on a
/// phone running mock mode; it is off in widget tests.
class FakeDeviceCheckService implements DeviceCheckService {
  FakeDeviceCheckService({
    this.cameraWorks = true,
    this.micWorks = true,
    this.probe = (online: true, roundTrip: const Duration(milliseconds: 120)),
    this.useCamera = false,
  });

  bool cameraWorks;
  bool micWorks;
  NetworkProbe probe;
  final bool useCamera;

  /// The last camera asked for, so tests can see the switch.
  bool? lastFront;

  /// Whether that camera was opened masked, and its mask.
  bool? lastFaceMaskOn;
  FakeFaceMask? lastMask;

  @override
  Future<CameraTest> openCamera({
    required bool front,
    required bool faceMaskOn,
  }) async {
    lastFront = front;
    lastFaceMaskOn = faceMaskOn;
    if (!cameraWorks) return (works: false, preview: null, mask: null);
    if (!useCamera) {
      final mask = lastMask = FakeFaceMask(on: faceMaskOn);
      return (works: true, preview: null, mask: mask);
    }
    try {
      return await _openPreview(front: front, faceMaskOn: faceMaskOn);
    } on Object catch (error) {
      // No camera is fine in mock mode: the screen shows a placeholder.
      appLogger.w('Camera preview unavailable', error: error);
      return (works: true, preview: null, mask: null);
    }
  }

  @override
  Future<bool> testMic() async => micWorks;

  @override
  Future<NetworkProbe> probeNetwork() async => probe;
}
