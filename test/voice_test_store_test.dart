import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/voice/data/voice_test_store_io.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';

void main() {
  late Directory temp;
  late VoiceTestStoreIo store;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('voice_test');
    store = VoiceTestStoreIo(root: () async => temp);
  });
  tearDown(() => temp.delete(recursive: true));

  const data = VoiceTestData(talks: [TalkResult(audioMs: 1000, falseCards: 2)]);

  test('keeps the results', () async {
    expect(await store.load(), const VoiceTestData());
    await store.save(data);
    await store.save(data);
    expect(await store.load(), data);
  });

  test('a broken results file is set aside, not lost', () async {
    File('${temp.path}/results.json').writeAsStringSync('{broken');
    expect(await store.load(), const VoiceTestData());
    expect(File('${temp.path}/results.json.bad').existsSync(), isTrue);
  });

  test('deletes the voice of one speaker, then of everybody', () async {
    final pcm = Uint8List.fromList([1, 2, 3, 4]);
    const one = (speaker: 1, round: VoiceRound.quiet, phrase: 3);
    const eleven = (speaker: 11, round: VoiceRound.noisy, phrase: 3);
    await store.saveRecording(one, pcm);
    await store.saveRecording(eleven, pcm);
    expect(await store.readRecording(one), pcm);

    await store.deleteRecordings(speaker: 1);
    expect(await store.readRecording(one), isNull);
    expect(await store.readRecording(eleven), pcm);

    await store.deleteRecordings();
    expect(await store.readRecording(eleven), isNull);
  });
}
