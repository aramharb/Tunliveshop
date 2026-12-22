import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_model.freezed.dart';

/// A speech model to download once.
class VoiceModelSpec {
  const VoiceModelSpec({
    required this.folder,
    required this.url,
    required this.bytes,
    required this.sha256,
    required this.files,
    required this.maxUnzippedBytes,
  });

  /// Its folder on the phone; a new version gets a new name.
  final String folder;
  final String url;

  /// Exact size and checksum of the zip.
  final int bytes;
  final String sha256;

  /// Files that must be there, and not empty, before the engine loads it.
  final List<String> files;
  final int maxUnzippedBytes;
}

/// `vosk-model-small-fr-0.22`, int8 (ADR 0019). `VOICE_MODEL_URL` changes the
/// address only: size and checksum stay the same.
const VoiceModelSpec frenchVoiceModel = VoiceModelSpec(
  folder: 'vosk-model-small-fr-0.22-int8',
  url: String.fromEnvironment(
    'VOICE_MODEL_URL',
    defaultValue:
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/'
        'vosk-model-small-fr-0.22-onnx-int8.zip',
  ),
  bytes: 31227798,
  sha256: 'dc3d056d9ab90e0a38e713188de7d533c27b1ff6a689d1da1b7d20870e5769e5',
  files: [
    'am/final.int8.onnx',
    'am/transition_model.mdl',
    'am/model_meta.json',
    'conf/model.conf',
    'conf/mfcc.conf',
    'graph/HCLr.fst',
    'graph/Gr.fst',
    'graph/disambig_tid.int',
    'graph/phones/word_boundary.int',
    'ivector/final.ie',
    'ivector/final.dubm',
    'ivector/final.mat',
    'ivector/global_cmvn.stats',
    'ivector/splice.conf',
  ],
  maxUnzippedBytes: 80000000,
);

/// Free space asked for before the download (ADR 0019).
const int voiceModelFreeMb = 120;

enum VoiceModelProblem {
  network,

  /// The file is not the one we expect; it was deleted.
  badFile,

  /// The phone could not write it, usually because it is full.
  storage,
}

/// Where the model stands on this phone.
@freezed
sealed class VoiceModelState with _$VoiceModelState {
  const factory VoiceModelState.checking() = VoiceModelChecking;

  /// Not here. [partBytes] were already downloaded before a stop.
  const factory VoiceModelState.missing({
    @Default(0) int partBytes,
    VoiceModelProblem? problem,
  }) = VoiceModelMissing;

  const factory VoiceModelState.downloading(int receivedBytes) =
      VoiceModelDownloading;

  /// Checking and unzipping.
  const factory VoiceModelState.installing() = VoiceModelInstalling;
  const factory VoiceModelState.ready(String path) = VoiceModelReady;
}
