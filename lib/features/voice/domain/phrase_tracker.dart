import 'dart:math';

import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';

/// Decides when a phrase is over and how long the phone took, one block of
/// 100 ms at a time.
///
/// A phrase ends when the engine hears 0.8 s of silence, or when its text has
/// not changed for 0.8 s while people keep talking (ADR 0019).
class PhraseTracker {
  static const int settleMs = 800;

  /// The sound levels kept to find where the voice stopped: 15 seconds.
  static const int _maxLevels = 150;

  final List<double> _levels = [];
  int _blocks = 0;
  int _readyMs = 0;
  int _workMs = 0;
  int _changedMs = 0;
  int _phraseStartMs = 0;
  String _text = '';

  int get audioMs => _blocks * VoiceAudio.blockMs;

  /// Total time spent recognising.
  int get workMs => _workMs;

  /// Counts one block of sound with its [level] and the [text] so far.
  /// [silence] is the engine's own end of phrase. Returns null when there is
  /// nothing new to tell.
  SpeechUpdate? add({
    required double level,
    required int workMicros,
    required String text,
    bool silence = false,
  }) {
    _blocks++;
    _levels.add(level);
    if (_levels.length > _maxLevels) _levels.removeAt(0);
    _countWork(workMicros);
    final changed = text != _text;
    if (changed) {
      _text = text;
      _changedMs = audioMs;
    }
    final over =
        _text.isNotEmpty && (silence || audioMs - _changedMs >= settleMs);
    if (over) return _end();
    return changed ? _update(isFinal: false) : null;
  }

  /// The recording is over: closes the phrase that was still open, if any.
  SpeechUpdate? finish({required String text, required int workMicros}) {
    if (text.isNotEmpty && text != _text) {
      _text = text;
      _changedMs = audioMs;
    }
    _countWork(workMicros);
    if (_text.isEmpty) return null;
    // Live, the card would have waited for the end of the silence.
    _readyMs = max(_readyMs, _changedMs + settleMs);
    return _end();
  }

  int _restMicros = 0;

  void _countWork(int micros) {
    _restMicros += micros;
    final ms = _restMicros ~/ 1000;
    _restMicros -= ms * 1000;
    _workMs += ms;
    // Work starts when the block has arrived and the previous one is done.
    _readyMs = max(_readyMs, audioMs) + ms;
  }

  SpeechUpdate _end() {
    final update = _update(isFinal: true);
    _text = '';
    _changedMs = audioMs;
    _phraseStartMs = audioMs;
    return update;
  }

  SpeechUpdate _update({required bool isFinal}) {
    final loud = lastLoudBlock(_levels);
    final firstMs = audioMs - _levels.length * VoiceAudio.blockMs;
    final loudMs = loud == null ? 0 : firstMs + loud * VoiceAudio.blockMs;
    return SpeechUpdate(
      text: _text,
      isFinal: isFinal,
      audioMs: audioMs,
      readyMs: _readyMs,
      // Lost in the noise: the last new word is the best we have.
      speechEndMs: loudMs > _phraseStartMs
          ? min(loudMs, _changedMs)
          : _changedMs,
    );
  }
}
