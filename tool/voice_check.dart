// Runs the app's own voice code on a computer, with the real model.
//
//   dart run tool/voice_check.dart <folder outside the repo> [file.wav ...]
//
// It downloads and checks the model in that folder the first time. Without WAV
// files it reads the model's own sample. WAV files must be 16 kHz, mono,
// 16-bit. Nothing is sent anywhere.
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/voice/data/sherpa_speech_recognizer.dart';
import 'package:souk_live/features/voice/data/voice_model_store_io.dart';
import 'package:souk_live/features/voice/domain/pcm.dart';
import 'package:souk_live/features/voice/domain/speech_update.dart';
import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Give a folder outside the repository for the model.');
    exitCode = 64;
    return;
  }
  final store = VoiceModelStoreIo(
    root: () async => Directory(args.first),
    mobileData: () async => false,
  );
  var state = await store.check();
  if (state is! VoiceModelReady) {
    await for (final step in store.install()) {
      if (step.runtimeType != state.runtimeType) stdout.writeln(step);
      state = step;
    }
  }
  if (state is! VoiceModelReady) {
    exitCode = 1;
    return;
  }

  if (Platform.isWindows) {
    // Some Windows PCs have another onnxruntime.dll in System32, which would
    // be found first.
    final folder = await sherpa.resolveSherpaOnnxPath();
    DynamicLibrary.open('$folder\\onnxruntime.dll');
  }
  final recognizer = SherpaSpeechRecognizer();
  final watch = Stopwatch()..start();
  final loaded = await recognizer.load(state.path);
  stdout.writeln('load: ${loaded is Ok} in ${watch.elapsedMilliseconds} ms');

  final files = args.length > 1
      ? args.sublist(1)
      : ['${state.path}/test_wavs/fr.wav'];
  for (final file in files) {
    final pcm = _pcm(File(file).readAsBytesSync());
    if (pcm == null) {
      stdout.writeln('$file: not a 16-bit mono WAV');
      continue;
    }
    // A second of quiet, as at the end of a real recording.
    final result = await recognizer.recognize(
      Uint8List.fromList([...pcm, ...Uint8List(VoiceAudio.blockBytes * 12)]),
    );
    stdout.writeln('$file: ${pcmMs(pcm.length)} ms');
    switch (result) {
      case Err():
        stdout.writeln('  failed');
      case Ok(value: final reading):
        reading.phrases.forEach(_show);
        stdout.writeln('  work ${reading.workMs} ms, ${reading.memoryMb} MB');
    }
  }
  await recognizer.dispose();
}

void _show(SpeechUpdate phrase) {
  final meaning = switch (parseVoiceCommand(phrase.text)) {
    VoiceNothing() => 'no command',
    VoiceUnclear() => 'unclear command',
    VoiceHeard(:final command) => '$command',
  };
  stdout
    ..writeln('  "${phrase.text}"')
    ..writeln('  $meaning')
    ..writeln('  delay ${phrase.readyMs - phrase.speechEndMs} ms');
}

/// The app's own recordings, or the model's sample (22 050 Hz) brought to
/// 16 kHz.
Uint8List? _pcm(Uint8List wav) {
  final own = decodeWav(wav);
  if (own != null) return own;
  final header = ByteData.sublistView(wav);
  final rate = header.getUint32(24, Endian.little);
  if (header.getUint16(22, Endian.little) != 1 ||
      header.getUint16(34, Endian.little) != 16) {
    return null;
  }
  final source = ByteData.sublistView(wav, 44);
  final count = source.lengthInBytes ~/ 2;
  final out = ByteData((count * VoiceAudio.sampleRate ~/ rate) * 2);
  for (var i = 0; i < out.lengthInBytes ~/ 2; i++) {
    final at = i * rate / VoiceAudio.sampleRate;
    final low = at.floor();
    final a = source.getInt16(low * 2, Endian.little);
    final b = low + 1 < count
        ? source.getInt16((low + 1) * 2, Endian.little)
        : a;
    out.setInt16(i * 2, (a + (b - a) * (at - low)).round(), Endian.little);
  }
  return out.buffer.asUint8List();
}
