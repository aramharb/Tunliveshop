import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/domain/voice_test_phrase.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The sentence the speaker reads, in French.
String phraseToSay(AppLocalizations l10n, VoiceTestPhrase phrase) {
  switch (phrase.expected) {
    case NextVoiceCommand():
      return l10n.voiceSayNext;
    case CancelVoiceCommand():
      return l10n.voiceSayCancel;
    case ProductVoiceCommand(
      :final code,
      :final priceMillimes,
      :final quantity,
    ):
      final price = switch (priceMillimes) {
        null => null,
        final p when p % 1000 == 0 => l10n.voiceSayPrice('${p ~/ 1000}'),
        final p => l10n.voiceSayPriceMillimes('${p ~/ 1000}', '${p % 1000}'),
      };
      final units = quantity == null
          ? null
          : l10n.voiceSayQuantity('$quantity');
      return [
        l10n.voiceSayCode('$code'),
        if (phrase.quantityFirst) ...[?units, ?price] else ...[?price, ?units],
      ].join(', ');
  }
}

/// What the app understood: `#025 · 15.000 DT · quantité 3`.
String commandText(AppLocalizations l10n, VoiceCommand command) =>
    switch (command) {
      NextVoiceCommand() => l10n.voiceSayNext,
      CancelVoiceCommand() => l10n.voiceSayCancel,
      ProductVoiceCommand(:final code, :final priceMillimes, :final quantity) =>
        [
          formatProductCode(code),
          if (priceMillimes != null) formatMillimes(priceMillimes),
          if (quantity != null) l10n.voiceSayQuantity('$quantity'),
        ].join(' · '),
    };

String roundText(AppLocalizations l10n, VoiceRound round) => switch (round) {
  VoiceRound.quiet => l10n.voiceRoundQuiet,
  VoiceRound.noisy => l10n.voiceRoundNoisy,
};

String scoreText(AppLocalizations l10n, PhraseScore score) => switch (score) {
  PhraseScore.correct => l10n.voiceScoreCorrect,
  PhraseScore.wrong => l10n.voiceScoreWrong,
  PhraseScore.missed => l10n.voiceScoreMissed,
};

String verdictText(AppLocalizations l10n, VoiceVerdict verdict) =>
    switch (verdict) {
      VoiceVerdict.notEnough => l10n.voiceVerdictNotEnough(
        '${VoicePassMark.speakers}',
        '${voiceTestPhrases.length}',
      ),
      VoiceVerdict.passed => l10n.voiceVerdictPassed,
      VoiceVerdict.failed => l10n.voiceVerdictFailed,
    };

/// `1.4`, or `-` when nothing was measured.
String secondsText(int? ms) =>
    ms == null ? '-' : (ms / 1000).toStringAsFixed(1);

/// `3:05`.
String clockText(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// The results of one round, line by line.
List<String> roundLines(
  AppLocalizations l10n,
  VoiceTestSummary summary,
  VoiceRound round,
) {
  final t = summary.round(round);
  if (t.phrases == 0) return const [];
  return [
    l10n.voiceRoundResult(
      roundText(l10n, round),
      '${t.correct}',
      '${t.wrong}',
      '${t.missed}',
      '${t.phrases}',
    ),
    l10n.voiceRoundPercent(
      t.correctPercent.toStringAsFixed(1),
      '${VoicePassMark.correctPercent}',
      t.wrongPercent.toStringAsFixed(1),
      '${VoicePassMark.wrongPercent}',
    ),
    l10n.voiceRoundSpeed(
      secondsText(t.delayP90Ms),
      secondsText(VoicePassMark.delayMs),
      t.realTimeFactor?.toStringAsFixed(2) ?? '-',
      '${VoicePassMark.realTimeFactor}',
      '${t.memoryMb ?? '-'}',
      '${VoicePassMark.memoryMb}',
    ),
    l10n.voiceSpeakersDone(
      '${summary.completeSpeakers(round)}',
      '${VoicePassMark.speakers}',
    ),
  ];
}

/// The whole summary, as shown on the screen and shared as text.
List<String> summaryLines(
  AppLocalizations l10n,
  VoiceTestSummary summary, {
  required bool realEngine,
}) {
  String share(VoiceTotals t) => '${t.correct}/${t.phrases}';
  return [
    if (!realEngine) l10n.voiceFakeEngine,
    verdictText(l10n, summary.verdict),
    for (final round in VoiceRound.values) ...roundLines(l10n, summary, round),
    for (final s in summary.speakers)
      l10n.voiceSpeakerResult(
        '$s',
        share(summary.speaker(s, VoiceRound.quiet)),
        share(summary.speaker(s, VoiceRound.noisy)),
      ),
    if (summary.talks.isNotEmpty)
      l10n.voiceFalseCards(
        '${summary.falseCards}',
        clockText(summary.talkMs ~/ 1000),
      ),
  ];
}
