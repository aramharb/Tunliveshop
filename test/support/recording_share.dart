import 'package:souk_live/core/share/share_service.dart';

/// Keeps what the app shares instead of opening the share sheet.
class RecordingShare implements ShareService {
  final files = <String, String>{};
  final byteFiles = <String, List<int>>{};
  final texts = <String>[];

  @override
  Future<void> shareFile({
    required String fileName,
    required String mimeType,
    required String text,
  }) async => files[fileName] = text;

  @override
  Future<void> shareBytes({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
  }) async => byteFiles[fileName] = bytes;

  @override
  Future<void> shareText(String text, {String? subject}) async =>
      texts.add(text);
}
