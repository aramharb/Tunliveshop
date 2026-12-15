import 'dart:convert';
import 'dart:typed_data';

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

  /// Shares [bytes] as a file named [fileName] (a PDF label…).
  Future<void> shareBytes({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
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
    await shareBytes(
      fileName: fileName,
      mimeType: mimeType,
      bytes: utf8.encode('﻿$text'),
    );
  }

  @override
  Future<void> shareBytes({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(bytes),
            mimeType: mimeType,
            name: fileName,
          ),
        ],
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
