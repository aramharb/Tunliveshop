import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/phrase_tracker.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';

/// [ms] of a square wave as loud as [level].
Uint8List _sound(int ms, int level) {
  final data = ByteData(ms * VoiceAudio.bytesPerMs);
  for (var i = 0; i < data.lengthInBytes; i += 2) {
    data.setInt16(i, i % 4 == 0 ? level : -level, Endian.little);
  }
  return data.buffer.asUint8List();
}

void main() {
  test('frames of any size become blocks of 100 ms, nothing lost', () {
    final blocks = PcmBlocks();
    final frame = Uint8List.fromList([for (var i = 0; i < 1001; i++) i % 251]);
    final out = [for (var i = 0; i < 10; i++) ...blocks.add(frame)];
    expect(out, hasLength(3));
    expect(out.every((b) => b.length == VoiceAudio.blockBytes), isTrue);
    final all = [for (var i = 0; i < 10; i++) ...frame];
    expect(out.expand((b) => b), all.take(3 * VoiceAudio.blockBytes));
  });

  test('a WAV file gives back the same sound', () {
    final pcm = _sound(200, 1000);
    expect(decodeWav(encodeWav(pcm)), pcm);
    expect(decodeWav(Uint8List(10)), isNull);
    expect(decodeWav(Uint8List(100)), isNull);
  });

  test('finds where the voice stops, also over noise', () {
    Uint8List recording(int background) => Uint8List.fromList([
      ..._sound(500, background),
      ..._sound(2000, 5000),
      ..._sound(1500, background),
    ]);
    expect(speechEndMs(recording(0)), 2500);
    expect(speechEndMs(recording(800)), 2500);
    expect(speechEndMs(_sound(2000, 0)), isNull);
    expect(speechEndMs(_sound(2000, 5000)), isNull);
  });

  group('the end of a phrase', () {
    late PhraseTracker tracker;
    setUp(() => tracker = PhraseTracker());

    List<SpeechUpdate> feed(
      int blocks,
      String text, {
      double level = 5000,
      int workMs = 10,
      bool silence = false,
    }) => [
      for (var i = 0; i < blocks; i++)
        ?tracker.add(
          level: level,
          workMicros: workMs * 1000,
          text: text,
          silence: silence && i == blocks - 1,
        ),
    ];

    test('comes when the text stays the same for 0.8 s', () {
      expect(feed(5, ''), isEmpty);
      expect(feed(1, 'code').single.isFinal, isFalse);
      expect(feed(7, 'code'), isEmpty);
      final end = feed(1, 'code').single;
      expect((end.isFinal, end.text, end.audioMs), (true, 'code', 1400));
    });

    test('comes with the silence of the engine', () {
      feed(5, 'code sept');
      final end = feed(3, 'code sept', level: 10, silence: true).last;
      expect(end.isFinal, isTrue);
      expect(end.speechEndMs, lessThanOrEqualTo(500));
    });

    test('silence without words is nothing', () {
      expect(feed(20, '', level: 10, silence: true), isEmpty);
    });

    test('a slow phone is counted in the delay', () {
      feed(1, 'code', workMs: 10);
      final fast = feed(8, 'code', workMs: 10).last;
      tracker = PhraseTracker();
      feed(1, 'code', workMs: 250);
      final slow = feed(8, 'code', workMs: 250).last;
      expect(fast.readyMs, 910);
      // 9 blocks of 250 ms, one after the other from the first block on.
      expect(slow.readyMs, 100 + 9 * 250);
    });

    test('a recording that stops early still waits its 0.8 s', () {
      feed(5, 'suivant');
      final end = tracker.finish(text: 'suivant', workMicros: 0)!;
      expect((end.isFinal, end.readyMs), (true, 900));
      expect(PhraseTracker().finish(text: '', workMicros: 0), isNull);
    });
  });
}
