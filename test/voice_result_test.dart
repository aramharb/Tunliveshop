import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/domain/voice_test_phrase.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';

const _said = VoiceCommand.product(code: 25, priceMillimes: 15000, quantity: 3);

PhraseResult _result({
  int speaker = 1,
  VoiceRound round = VoiceRound.quiet,
  int phrase = 1,
  PhraseScore score = PhraseScore.correct,
  int? delayMs = 1000,
  int workMs = 200,
  int memoryMb = 200,
}) => PhraseResult(
  speaker: speaker,
  round: round,
  phrase: phrase,
  score: score,
  heard: 'code',
  commands: const [],
  delayMs: delayMs,
  workMs: workMs,
  audioMs: 1000,
  memoryMb: memoryMb,
);

/// [speakers] people who said the whole list in both rounds. The first
/// [wrong] and next [missed] noisy phrases are not correct.
VoiceTestData _fullTest({
  int speakers = 5,
  int wrong = 0,
  int missed = 0,
  int delayMs = 1000,
  int workMs = 200,
  int memoryMb = 200,
}) {
  var noisy = 0;
  return VoiceTestData(
    phrases: [
      for (final round in VoiceRound.values)
        for (var s = 1; s <= speakers; s++)
          for (final p in voiceTestPhrases)
            _result(
              speaker: s,
              round: round,
              phrase: p.number,
              delayMs: delayMs,
              workMs: workMs,
              memoryMb: memoryMb,
              score: round == VoiceRound.quiet
                  ? PhraseScore.correct
                  : switch (noisy++) {
                      final i when i < wrong => PhraseScore.wrong,
                      final i when i < wrong + missed => PhraseScore.missed,
                      _ => PhraseScore.correct,
                    },
            ),
    ],
  );
}

VoiceVerdict _verdict(VoiceTestData data) => VoiceTestSummary(data).verdict;

void main() {
  test('the list follows ADR 0019', () {
    expect(voiceTestPhrases.map((p) => p.number), [
      for (var i = 1; i <= 20; i++) i,
    ]);
    final products = [
      for (final p in voiceTestPhrases)
        if (p.expected case final ProductVoiceCommand c) c,
    ];
    final full = products.where(
      (c) => c.priceMillimes != null && c.quantity != null,
    );
    expect(full, hasLength(12));
    expect(products, hasLength(15));
    expect(
      voiceTestPhrases.where((p) => p.expected is NextVoiceCommand),
      hasLength(3),
    );
    expect(voiceTestPhrases.where((p) => p.cardShowing), hasLength(2));
    expect(
      products.where((c) => (c.priceMillimes ?? 0) % 1000 != 0).length,
      greaterThanOrEqualTo(4),
    );
    expect({for (final c in products) '${c.code}'.length}, {1, 2, 3});
    final quantities = [for (final c in products) ?c.quantity]..sort();
    expect((quantities.first, quantities.last), (1, 50));
  });

  test('a phrase is correct, wrong or missed', () {
    PhraseScore score(List<VoiceCommand> got) => scorePhrase(_said, got);
    expect(score([_said]), PhraseScore.correct);
    expect(score([]), PhraseScore.missed);
    // A value left out.
    expect(
      score([const VoiceCommand.product(code: 25, quantity: 3)]),
      PhraseScore.missed,
    );
    expect(
      score([const VoiceCommand.product(code: 26, priceMillimes: 15000)]),
      PhraseScore.wrong,
    );
    expect(
      score([const VoiceCommand.product(code: 25, priceMillimes: 5000)]),
      PhraseScore.wrong,
    );
    expect(score([const VoiceCommand.next()]), PhraseScore.wrong);
    // Something extra.
    expect(score([_said, const VoiceCommand.next()]), PhraseScore.wrong);
    // A value nobody said.
    expect(
      scorePhrase(const VoiceCommand.product(code: 25), [_said]),
      PhraseScore.wrong,
    );
  });

  test('totals: percentages, 9 delays out of 10, speed and memory', () {
    final totals = VoiceTotals.of([
      for (var i = 1; i <= 10; i++)
        _result(delayMs: i * 100, workMs: 300, memoryMb: 100 + i),
      _result(score: PhraseScore.missed, delayMs: null, workMs: 300),
      _result(score: PhraseScore.wrong, delayMs: null, workMs: 300),
    ]);
    expect(totals.phrases, 12);
    expect((totals.correct, totals.wrong, totals.missed), (10, 1, 1));
    expect(totals.correctPercent, closeTo(83.3, 0.1));
    expect(totals.wrongPercent, closeTo(8.3, 0.1));
    expect(totals.delayP90Ms, 900);
    expect(totals.realTimeFactor, closeTo(0.3, 0.001));
    expect(totals.memoryMb, 200);
    expect(VoiceTotals.of(const []).meetsPassMark, isFalse);
  });

  group('the pass mark', () {
    test('exactly on the limits passes', () {
      expect(_verdict(_fullTest(wrong: 2, missed: 8)), VoiceVerdict.passed);
      expect(
        _verdict(_fullTest(delayMs: 1500, workMs: 500, memoryMb: 300)),
        VoiceVerdict.passed,
      );
    });

    test('one step over any limit fails, even in one round only', () {
      expect(_verdict(_fullTest(wrong: 3)), VoiceVerdict.failed);
      expect(_verdict(_fullTest(missed: 11)), VoiceVerdict.failed);
      expect(_verdict(_fullTest(delayMs: 1501)), VoiceVerdict.failed);
      expect(_verdict(_fullTest(workMs: 501)), VoiceVerdict.failed);
      expect(_verdict(_fullTest(memoryMb: 301)), VoiceVerdict.failed);
    });

    test('no verdict before 5 whole speakers in both rounds', () {
      expect(_verdict(const VoiceTestData()), VoiceVerdict.notEnough);
      expect(_verdict(_fullTest(speakers: 4)), VoiceVerdict.notEnough);
      final full = _fullTest();
      expect(
        _verdict(full.copyWith(phrases: full.phrases.sublist(1))),
        VoiceVerdict.notEnough,
      );
      // A sixth speaker who stopped half way is not left out in silence.
      expect(
        _verdict(
          full.copyWith(phrases: [...full.phrases, _result(speaker: 6)]),
        ),
        VoiceVerdict.notEnough,
      );
    });
  });

  test('the practice speaker is never counted', () {
    final summary = VoiceTestSummary(
      VoiceTestData(
        phrases: [
          _result(speaker: practiceSpeaker),
          _result(speaker: 2),
        ],
      ),
    );
    expect(summary.speakers, [2]);
    expect(summary.round(VoiceRound.quiet).phrases, 1);
  });

  test('the CSV has one full line per phrase', () {
    final csv = voiceResultsCsv(
      VoiceTestData(
        phrases: [
          _result().copyWith(heard: 'code "25", prix', commands: [_said]),
          _result(speaker: 0, phrase: 7, delayMs: null),
        ],
      ),
      engine: 'FAKE',
    );
    expect(csv.split('\n').skip(1), [
      'FAKE,1,true,quiet,1,correct,product,25,15000,3,product,25,15000,3,1,'
          '"code ""25"", prix",1000,200,1000,200',
      'FAKE,0,false,quiet,7,correct,next,,,,,,,,0,code,,200,1000,200',
    ]);
  });

  test('results survive saving and loading', () {
    final data = VoiceTestData(
      phrases: [
        _result().copyWith(commands: [_said, const VoiceCommand.cancel()]),
      ],
      talks: const [TalkResult(audioMs: 600000, falseCards: 1)],
    );
    final saved = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    expect(VoiceTestData.fromJson(saved), data);
  });
}
