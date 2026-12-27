// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_test_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PhraseResult _$PhraseResultFromJson(Map<String, dynamic> json) =>
    _PhraseResult(
      speaker: (json['speaker'] as num).toInt(),
      round: $enumDecode(_$VoiceRoundEnumMap, json['round']),
      phrase: (json['phrase'] as num).toInt(),
      score: $enumDecode(_$PhraseScoreEnumMap, json['score']),
      heard: json['heard'] as String,
      commands: (json['commands'] as List<dynamic>)
          .map((e) => VoiceCommand.fromJson(e as Map<String, dynamic>))
          .toList(),
      delayMs: (json['delayMs'] as num?)?.toInt(),
      workMs: (json['workMs'] as num).toInt(),
      audioMs: (json['audioMs'] as num).toInt(),
      memoryMb: (json['memoryMb'] as num).toInt(),
    );

Map<String, dynamic> _$PhraseResultToJson(_PhraseResult instance) =>
    <String, dynamic>{
      'speaker': instance.speaker,
      'round': _$VoiceRoundEnumMap[instance.round]!,
      'phrase': instance.phrase,
      'score': _$PhraseScoreEnumMap[instance.score]!,
      'heard': instance.heard,
      'commands': instance.commands,
      'delayMs': instance.delayMs,
      'workMs': instance.workMs,
      'audioMs': instance.audioMs,
      'memoryMb': instance.memoryMb,
    };

const _$VoiceRoundEnumMap = {
  VoiceRound.quiet: 'quiet',
  VoiceRound.noisy: 'noisy',
};

const _$PhraseScoreEnumMap = {
  PhraseScore.correct: 'correct',
  PhraseScore.wrong: 'wrong',
  PhraseScore.missed: 'missed',
};

_TalkResult _$TalkResultFromJson(Map<String, dynamic> json) => _TalkResult(
  audioMs: (json['audioMs'] as num).toInt(),
  falseCards: (json['falseCards'] as num).toInt(),
);

Map<String, dynamic> _$TalkResultToJson(_TalkResult instance) =>
    <String, dynamic>{
      'audioMs': instance.audioMs,
      'falseCards': instance.falseCards,
    };

_VoiceTestData _$VoiceTestDataFromJson(Map<String, dynamic> json) =>
    _VoiceTestData(
      phrases:
          (json['phrases'] as List<dynamic>?)
              ?.map((e) => PhraseResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      talks:
          (json['talks'] as List<dynamic>?)
              ?.map((e) => TalkResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$VoiceTestDataToJson(_VoiceTestData instance) =>
    <String, dynamic>{'phrases': instance.phrases, 'talks': instance.talks};
