import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/domain/voice_test_phrase.dart';

part 'voice_test_result.freezed.dart';
part 'voice_test_result.g.dart';

/// Where the phrases are said: a quiet room, or live noise (music, people).
enum VoiceRound { quiet, noisy }

/// How a phrase is scored (ADR 0019).
enum PhraseScore {
  /// Every value matches and nothing extra was understood.
  correct,

  /// A command appeared that was not the one said.
  wrong,

  /// Nothing appeared, or a value was left out.
  missed,
}

/// The pass mark of ADR 0019.
abstract final class VoicePassMark {
  static const int speakers = 5;
  static const int correctPercent = 90;
  static const int wrongPercent = 2;
  static const int delayMs = 1500;
  static const double realTimeFactor = 0.5;
  static const int memoryMb = 300;
}

/// Speaker 0 is for trying things out and is never counted.
const int practiceSpeaker = 0;

/// The result of one phrase by one speaker in one round.
@freezed
abstract class PhraseResult with _$PhraseResult {
  const factory PhraseResult({
    /// A number, never a name.
    required int speaker,
    required VoiceRound round,
    required int phrase,
    required PhraseScore score,

    /// The raw text of the recogniser.
    required String heard,

    /// Every command understood in the recording, usually one.
    required List<VoiceCommand> commands,

    /// From the end of the phrase to the card; null when no card appeared.
    int? delayMs,

    /// Time spent recognising, and length of the audio.
    required int workMs,
    required int audioMs,

    /// Extra memory of the recogniser, at its highest.
    required int memoryMb,
  }) = _PhraseResult;

  factory PhraseResult.fromJson(Map<String, dynamic> json) =>
      _$PhraseResultFromJson(json);
}

/// Normal selling talk with no command in it: every card is a false one.
@freezed
abstract class TalkResult with _$TalkResult {
  const factory TalkResult({required int audioMs, required int falseCards}) =
      _TalkResult;

  factory TalkResult.fromJson(Map<String, dynamic> json) =>
      _$TalkResultFromJson(json);
}

/// Everything the test phone keeps: numbers and recognised text, no sound.
@freezed
abstract class VoiceTestData with _$VoiceTestData {
  const factory VoiceTestData({
    @Default([]) List<PhraseResult> phrases,
    @Default([]) List<TalkResult> talks,
  }) = _VoiceTestData;

  factory VoiceTestData.fromJson(Map<String, dynamic> json) =>
      _$VoiceTestDataFromJson(json);
}

/// Scores what was understood against what was said. An unexpected command is
/// always [PhraseScore.wrong], also when the right one came with it.
PhraseScore scorePhrase(VoiceCommand expected, List<VoiceCommand> commands) {
  if (commands.isEmpty) return PhraseScore.missed;
  if (commands.length > 1) return PhraseScore.wrong;
  final heard = commands.single;
  if (heard == expected) return PhraseScore.correct;
  if (expected is ProductVoiceCommand && heard is ProductVoiceCommand) {
    final leftOut =
        heard.code == expected.code &&
        (heard.priceMillimes == null ||
            heard.priceMillimes == expected.priceMillimes) &&
        (heard.quantity == null || heard.quantity == expected.quantity);
    if (leftOut) return PhraseScore.missed;
  }
  return PhraseScore.wrong;
}

/// The totals of a set of phrases. A field is null while there is no data.
@freezed
abstract class VoiceTotals with _$VoiceTotals {
  const factory VoiceTotals({
    required int phrases,
    required int correct,
    required int wrong,
    required int missed,

    /// 9 cards out of 10 came at least this fast.
    int? delayP90Ms,
    double? realTimeFactor,
    int? memoryMb,
  }) = _VoiceTotals;

  const VoiceTotals._();

  factory VoiceTotals.of(Iterable<PhraseResult> results) {
    final list = results.toList();
    int count(PhraseScore s) => list.where((r) => r.score == s).length;
    final delays = [for (final r in list) ?r.delayMs]..sort();
    final audio = list.fold(0, (sum, r) => sum + r.audioMs);
    final work = list.fold(0, (sum, r) => sum + r.workMs);
    return VoiceTotals(
      phrases: list.length,
      correct: count(PhraseScore.correct),
      wrong: count(PhraseScore.wrong),
      missed: count(PhraseScore.missed),
      delayP90Ms: delays.isEmpty
          ? null
          : delays[(delays.length * 9 / 10).ceil() - 1],
      realTimeFactor: audio == 0 ? null : work / audio,
      memoryMb: list.isEmpty
          ? null
          : list.map((r) => r.memoryMb).reduce((a, b) => a > b ? a : b),
    );
  }

  double get correctPercent => phrases == 0 ? 0 : correct * 100 / phrases;
  double get wrongPercent => phrases == 0 ? 0 : wrong * 100 / phrases;

  /// Whether these numbers meet the pass mark (not the number of speakers).
  bool get meetsPassMark =>
      phrases > 0 &&
      // Whole numbers, so 90% is exactly 90%.
      correct * 100 >= VoicePassMark.correctPercent * phrases &&
      wrong * 100 <= VoicePassMark.wrongPercent * phrases &&
      (delayP90Ms ?? VoicePassMark.delayMs + 1) <= VoicePassMark.delayMs &&
      (realTimeFactor ?? 1) <= VoicePassMark.realTimeFactor &&
      (memoryMb ?? 0) <= VoicePassMark.memoryMb;
}

enum VoiceVerdict { notEnough, passed, failed }

/// The summary of the counted speakers, shown on the screen and shared.
class VoiceTestSummary {
  VoiceTestSummary(VoiceTestData data)
    : _counted = [
        for (final r in data.phrases)
          if (r.speaker != practiceSpeaker) r,
      ],
      talks = data.talks;

  final List<PhraseResult> _counted;
  final List<TalkResult> talks;

  List<int> get speakers =>
      {for (final r in _counted) r.speaker}.toList()..sort();

  VoiceTotals round(VoiceRound round) =>
      VoiceTotals.of(_counted.where((r) => r.round == round));

  VoiceTotals speaker(int speaker, VoiceRound round) => VoiceTotals.of(
    _counted.where((r) => r.speaker == speaker && r.round == round),
  );

  /// Speakers who said the whole list in [round].
  int completeSpeakers(VoiceRound round) => speakers
      .where((s) => speaker(s, round).phrases == voiceTestPhrases.length)
      .length;

  int get falseCards => talks.fold(0, (sum, t) => sum + t.falseCards);
  int get talkMs => talks.fold(0, (sum, t) => sum + t.audioMs);

  /// Both rounds must pass, each on its own, and every speaker who started a
  /// round must have finished it: nobody is left out of the count.
  ///
  /// It covers what this screen measures. The load with the camera sending
  /// video and the false cards are judged by people (ADR 0019).
  VoiceVerdict get verdict {
    for (final r in VoiceRound.values) {
      final complete = completeSpeakers(r);
      if (complete < VoicePassMark.speakers || complete < speakers.length) {
        return VoiceVerdict.notEnough;
      }
    }
    return VoiceRound.values.every((r) => round(r).meetsPassMark)
        ? VoiceVerdict.passed
        : VoiceVerdict.failed;
  }
}

/// One line per phrase, for a spreadsheet. [engine] tells real results from
/// ones made with the fake recogniser.
String voiceResultsCsv(VoiceTestData data, {required String engine}) {
  String cell(Object? value) {
    final text = '${value ?? ''}';
    return RegExp('[",;\n\r]').hasMatch(text)
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  List<Object?> values(VoiceCommand? c) => switch (c) {
    null => [null, null, null, null],
    ProductVoiceCommand(:final code, :final priceMillimes, :final quantity) => [
      'product',
      code,
      priceMillimes,
      quantity,
    ],
    NextVoiceCommand() => ['next', null, null, null],
    CancelVoiceCommand() => ['cancel', null, null, null],
  };

  final rows = <List<Object?>>[
    [
      'engine', 'speaker', 'counted', 'round', 'phrase', 'score', //
      'expected', 'expected_code', 'expected_price_millimes',
      'expected_quantity',
      'got', 'got_code', 'got_price_millimes', 'got_quantity',
      'commands', 'heard', 'delay_ms', 'work_ms', 'audio_ms', 'memory_mb',
    ],
    for (final r in data.phrases)
      [
        engine,
        r.speaker,
        r.speaker != practiceSpeaker,
        r.round.name,
        r.phrase,
        r.score.name,
        ...values(voiceTestPhrases[r.phrase - 1].expected),
        ...values(r.commands.firstOrNull),
        r.commands.length,
        r.heard,
        r.delayMs,
        r.workMs,
        r.audioMs,
        r.memoryMb,
      ],
  ];
  return rows.map((row) => row.map(cell).join(',')).join('\n');
}
