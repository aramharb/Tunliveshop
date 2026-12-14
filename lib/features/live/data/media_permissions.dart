import 'package:permission_handler/permission_handler.dart';

import 'package:souk_live/core/app_logger.dart';

/// Asks for camera and microphone before a seller goes on air.
/// Returns false when either is refused or the platform has no handler.
Future<bool> ensureCameraAndMic() async {
  try {
    final statuses = await [Permission.camera, Permission.microphone].request();
    return statuses.values.every((s) => s.isGranted || s.isLimited);
  } on Object catch (error) {
    appLogger.w('Camera permission check failed', error: error);
    return false;
  }
}
