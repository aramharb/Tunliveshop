import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/voice/data/voice_test_store.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';

/// WAV files and one JSON file in the app's private folder [root].
class VoiceTestStoreIo implements VoiceTestStore {
  VoiceTestStoreIo({required this.root});

  final Future<Directory> Function() root;

  Future<File> _results() async => File('${(await root()).path}/results.json');

  Future<Directory> _recordings() async =>
      Directory('${(await root()).path}/recordings');

  Future<File> _wav(RecordingKey key) async => File(
    '${(await _recordings()).path}/'
    '${_prefix(key.speaker)}${key.round.name}_${key.phrase}.wav',
  );

  static String _prefix(int speaker) => 'speaker${speaker}_';

  @override
  Future<VoiceTestData> load() async {
    final file = await _results();
    if (!file.existsSync()) return const VoiceTestData();
    try {
      return VoiceTestData.fromJson(
        jsonDecode(await file.readAsString()) as Map<String, dynamic>,
      );
    } on Object catch (error) {
      // Kept aside, not overwritten: results are hours of people's work.
      appLogger.w('Voice test results unreadable', error: error.runtimeType);
      await file.rename('${file.path}.bad');
      return const VoiceTestData();
    }
  }

  @override
  Future<void> save(VoiceTestData data) async {
    final file = await _results();
    await file.parent.create(recursive: true);
    // Written next to it first, so a crash never leaves half a file.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(data.toJson()), flush: true);
    await temp.rename(file.path);
  }

  @override
  Future<void> saveRecording(RecordingKey key, Uint8List pcm) async {
    final file = await _wav(key);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(encodeWav(pcm), flush: true);
  }

  @override
  Future<Uint8List?> readRecording(RecordingKey key) async {
    final file = await _wav(key);
    return file.existsSync() ? decodeWav(await file.readAsBytes()) : null;
  }

  @override
  Future<void> deleteRecordings({int? speaker}) async {
    final folder = await _recordings();
    if (!folder.existsSync()) return;
    if (speaker == null) {
      await folder.delete(recursive: true);
      return;
    }
    for (final file in folder.listSync()) {
      if (file.uri.pathSegments.last.startsWith(_prefix(speaker))) {
        await file.delete();
      }
    }
  }
}
