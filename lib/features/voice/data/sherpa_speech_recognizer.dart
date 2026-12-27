import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/voice/data/speech_recognizer.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/phrase_tracker.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';

/// `sherpa_onnx` with a Vosk model, in one background isolate that owns the
/// recogniser (ADR 0019). The app's isolate only sends blocks of sound.
class SherpaSpeechRecognizer implements SpeechRecognizer {
  final _updates = StreamController<SpeechUpdate>.broadcast();
  final _fromWorker = ReceivePort();
  final _ready = Completer<Result<void>>();
  Completer<Result<SpeechReading>>? _recording;
  SendPort? _worker;
  bool _closing = false;

  @override
  Stream<SpeechUpdate> get updates => _updates.stream;

  @override
  Future<Result<void>> load(String modelPath) async {
    _fromWorker.listen(_onMessage);
    await Isolate.spawn(
      _runWorker,
      (_fromWorker.sendPort, modelPath),
      onError: _fromWorker.sendPort,
      onExit: _fromWorker.sendPort,
      debugName: 'voice',
    );
    return _ready.future;
  }

  void _onMessage(Object? message) {
    switch (message) {
      case final SendPort port:
        _worker = port;
        _ready.complete(const Ok(null));
        // Closed while the model was still loading.
        if (_closing) port.send(const _Close());
      case final SpeechUpdate update:
        if (!_closing) _updates.add(update);
      case final SpeechReading reading:
        _recording?.complete(Ok(reading));
        _recording = null;
      // Null when the isolate ended, a list of texts when it crashed.
      default:
        _onWorkerGone(message);
    }
  }

  void _onWorkerGone(Object? error) {
    _worker = null;
    _fromWorker.close();
    if (_closing) return;
    // Only the engine's error: never recognised text.
    appLogger.w('Voice recogniser stopped', error: error);
    const failure = Err<Never>(StreamFailure('voice'));
    if (!_ready.isCompleted) _ready.complete(failure);
    _recording?.complete(failure);
    _recording = null;
    _updates.addError(const StreamFailure('voice'));
  }

  @override
  void restart() => _worker?.send(const _Restart());

  @override
  void addBlock(Uint8List pcm) => _worker?.send(_Block(pcm));

  @override
  Future<Result<SpeechReading>> recognize(Uint8List pcm) async {
    final worker = _worker;
    if (worker == null || _recording != null) {
      return const Err(StreamFailure('voice'));
    }
    final recording = _recording = Completer();
    worker.send(_Recording(pcm));
    return recording.future;
  }

  @override
  Future<void> dispose() async {
    _closing = true;
    _recording?.complete(const Err(StreamFailure('voice')));
    _recording = null;
    // The worker frees the engine, ends, and its exit closes the port.
    _worker?.send(const _Close());
    await _updates.close();
  }
}

class _Restart {
  const _Restart();
}

class _Close {
  const _Close();
}

class _Block {
  const _Block(this.pcm);
  final Uint8List pcm;
}

class _Recording {
  const _Recording(this.pcm);
  final Uint8List pcm;
}

Future<void> _runWorker((SendPort, String) args) async {
  final (toApp, modelPath) = args;
  final engine = await _Engine.open(modelPath);
  final inbox = ReceivePort();
  toApp.send(inbox.sendPort);
  await for (final message in inbox) {
    switch (message) {
      case _Block(:final pcm):
        final update = engine.add(pcm);
        if (update != null) toApp.send(update);
      case _Recording(:final pcm):
        toApp.send(engine.recognize(pcm));
      case _Restart():
        engine.restart();
      case _Close():
        inbox.close();
    }
  }
  engine.close();
}

/// The recogniser itself; it lives in the background isolate only.
class _Engine {
  _Engine._(this._recognizer, this._memoryBefore)
    : _stream = _recognizer.createStream();

  static Future<_Engine> open(String modelPath) async {
    final memoryBefore = ProcessInfo.currentRss;
    await sherpa.initBindingsAsync();
    final silence = PhraseTracker.settleMs / 1000;
    final recognizer = sherpa.OnlineRecognizer(
      sherpa.OnlineRecognizerConfig(
        model: sherpa.OnlineModelConfig(
          kaldi: sherpa.KaldiModelConfig(modelDir: modelPath),
          tokens: '',
          numThreads: 1,
          debug: false,
        ),
        rule1MinTrailingSilence: silence,
        rule2MinTrailingSilence: silence,
      ),
    );
    return _Engine._(recognizer, memoryBefore);
  }

  final sherpa.OnlineRecognizer _recognizer;
  final int _memoryBefore;
  sherpa.OnlineStream _stream;
  PhraseTracker _tracker = PhraseTracker();
  int _highestMemory = 0;

  void restart() {
    _stream.free();
    _stream = _recognizer.createStream();
    _tracker = PhraseTracker();
  }

  SpeechUpdate? add(Uint8List pcm) {
    final watch = Stopwatch()..start();
    _accept(pcmToFloat(pcm));
    final silence = _recognizer.isEndpoint(_stream);
    final text = _recognizer.getResult(_stream).text.trim();
    final update = _tracker.add(
      level: pcmLevel(pcm),
      workMicros: watch.elapsedMicroseconds,
      text: text,
      silence: silence,
    );
    if (silence || (update?.isFinal ?? false)) _recognizer.reset(_stream);
    return update;
  }

  SpeechReading recognize(Uint8List pcm) {
    restart();
    final phrases = <SpeechUpdate>[];
    for (final block in PcmBlocks().add(pcm)) {
      final update = add(block);
      if (update != null && update.isFinal) phrases.add(update);
    }
    final watch = Stopwatch()..start();
    _stream.inputFinished();
    _decode();
    final last = _tracker.finish(
      text: _recognizer.getResult(_stream).text.trim(),
      workMicros: watch.elapsedMicroseconds,
    );
    if (last != null) phrases.add(last);
    final reading = SpeechReading(
      phrases: phrases,
      workMs: _tracker.workMs,
      memoryMb: _memory(),
    );
    restart();
    return reading;
  }

  void _accept(Float32List samples) {
    _stream.acceptWaveform(samples: samples, sampleRate: VoiceAudio.sampleRate);
    _decode();
  }

  void _decode() {
    while (_recognizer.isReady(_stream)) {
      _recognizer.decode(_stream);
    }
  }

  /// The highest extra memory seen so far, in MB.
  int _memory() {
    final used = (ProcessInfo.currentRss - _memoryBefore) ~/ (1024 * 1024);
    return _highestMemory = max(_highestMemory, used);
  }

  void close() {
    _stream.free();
    _recognizer.free();
  }
}
