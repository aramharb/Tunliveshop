import 'dart:math';
import 'dart:typed_data';

/// The recogniser's audio: 16 kHz, one channel, 16-bit samples.
abstract final class VoiceAudio {
  static const int sampleRate = 16000;
  static const int blockMs = 100;
  static const int bytesPerMs = sampleRate * 2 ~/ 1000;
  static const int blockBytes = blockMs * bytesPerMs;
}

int pcmMs(int bytes) => bytes ~/ VoiceAudio.bytesPerMs;

/// Cuts PCM frames of any size into blocks of 100 ms.
class PcmBlocks {
  final BytesBuilder _held = BytesBuilder();

  List<Uint8List> add(Uint8List frame) {
    _held.add(frame);
    if (_held.length < VoiceAudio.blockBytes) return const [];
    final bytes = _held.takeBytes();
    final whole = bytes.length - bytes.length % VoiceAudio.blockBytes;
    _held.add(Uint8List.sublistView(bytes, whole));
    return [
      for (var i = 0; i < whole; i += VoiceAudio.blockBytes)
        // A copy, so every block starts at an even address.
        Uint8List.fromList(
          Uint8List.sublistView(bytes, i, i + VoiceAudio.blockBytes),
        ),
    ];
  }
}

/// The samples of [pcm] between -1 and 1, as the engine wants them.
Float32List pcmToFloat(Uint8List pcm) {
  final data = ByteData.sublistView(pcm);
  final samples = Float32List(pcm.length ~/ 2);
  for (var i = 0; i < samples.length; i++) {
    samples[i] = data.getInt16(i * 2, Endian.little) / 32768;
  }
  return samples;
}

/// The loudness (RMS, 0 to 32768) of a block.
double pcmLevel(Uint8List pcm) {
  final count = pcm.length ~/ 2;
  if (count == 0) return 0;
  final data = ByteData.sublistView(pcm);
  var sum = 0.0;
  for (var i = 0; i < count; i++) {
    final s = data.getInt16(i * 2, Endian.little);
    sum += s * s;
  }
  return sqrt(sum / count);
}

/// The index just after the last block clearly louder than the background,
/// or null when nothing stands out.
int? lastLoudBlock(List<double> levels) {
  if (levels.isEmpty) return null;
  final sorted = [...levels]..sort();
  final background = sorted[sorted.length ~/ 10];
  final limit = max(background * 3, 200);
  final last = levels.lastIndexWhere((l) => l > limit);
  return last < 0 ? null : last + 1;
}

/// When the voice stops in a whole recording, or null when it is lost in
/// the noise.
int? speechEndMs(Uint8List pcm) {
  final levels = [
    for (
      var i = 0;
      i + VoiceAudio.blockBytes <= pcm.length;
      i += VoiceAudio.blockBytes
    )
      pcmLevel(Uint8List.sublistView(pcm, i, i + VoiceAudio.blockBytes)),
  ];
  final last = lastLoudBlock(levels);
  return last == null ? null : last * VoiceAudio.blockMs;
}

const int _headerBytes = 44;

/// A WAV file holding [pcm].
Uint8List encodeWav(Uint8List pcm) {
  final wav = Uint8List(_headerBytes + pcm.length);
  final header = ByteData.sublistView(wav);
  void tag(int at, String text) => wav.setAll(at, text.codeUnits);
  tag(0, 'RIFF');
  header.setUint32(4, 36 + pcm.length, Endian.little);
  tag(8, 'WAVEfmt ');
  header
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, VoiceAudio.sampleRate, Endian.little)
    ..setUint32(28, VoiceAudio.sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  tag(36, 'data');
  header.setUint32(40, pcm.length, Endian.little);
  wav.setAll(_headerBytes, pcm);
  return wav;
}

/// The sound of a WAV file made by [encodeWav], or null when it is another
/// kind of file.
Uint8List? decodeWav(Uint8List wav) {
  if (wav.length < _headerBytes) return null;
  final header = ByteData.sublistView(wav);
  final ok =
      String.fromCharCodes(wav, 0, 4) == 'RIFF' &&
      String.fromCharCodes(wav, 8, 12) == 'WAVE' &&
      String.fromCharCodes(wav, 36, 40) == 'data' &&
      header.getUint16(22, Endian.little) == 1 &&
      header.getUint32(24, Endian.little) == VoiceAudio.sampleRate &&
      header.getUint16(34, Endian.little) == 16;
  return ok ? Uint8List.fromList(wav.sublist(_headerBytes)) : null;
}
