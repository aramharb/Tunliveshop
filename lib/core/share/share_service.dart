import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'share_service.g.dart';

/// Hands a file or a text to the phone's share sheet (save to Files, send by
/// WhatsApp or mail…). Tests replace it with a recorder.
abstract interface class ShareService {
  /// Shares [text] as a file named [fileName].
  Future<void> shareFile({
    required String fileName,
    required String mimeType,
    required String text,
  });

  /// Shares plain [text].
  Future<void> shareText(String text, {String? subject});
}

class DeviceShareService implements ShareService {
  @override
  Future<void> shareFile({
    required String fileName,
    required String mimeType,
    required String text,
  }) async {
    // A byte-order mark lets Excel read accents and Arabic in a CSV.
    final bytes = utf8.encode('﻿$text');
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  }

  @override
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}

@Riverpod(keepAlive: true)
ShareService shareService(Ref ref) => DeviceShareService();
