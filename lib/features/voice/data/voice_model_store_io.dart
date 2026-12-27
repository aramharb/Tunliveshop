import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/voice/data/voice_model_store.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';

/// Keeps the model in [root], one folder per version.
class VoiceModelStoreIo implements VoiceModelStore {
  VoiceModelStoreIo({
    required this.root,
    required this.mobileData,
    this.spec = frenchVoiceModel,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
             ),
           );

  final Future<Directory> Function() root;
  final Future<bool> Function() mobileData;
  final VoiceModelSpec spec;
  final Dio _dio;
  CancelToken? _cancel;

  Future<Directory> _folder() async =>
      Directory('${(await root()).path}/${spec.folder}');
  Future<File> _part() async =>
      File('${(await root()).path}/${spec.folder}.zip.part');

  @override
  Future<bool> onMobileData() => mobileData();

  @override
  Future<VoiceModelState> check() async {
    final folder = await _folder();
    if (_isComplete(folder.path, spec)) {
      return VoiceModelState.ready(folder.path);
    }
    return _missing();
  }

  Future<VoiceModelState> _missing([VoiceModelProblem? problem]) async {
    final part = await _part();
    return VoiceModelState.missing(
      partBytes: part.existsSync() ? part.lengthSync() : 0,
      problem: problem,
    );
  }

  @override
  void cancel() => _cancel?.cancel();

  @override
  Future<VoiceModelState> delete() async {
    cancel();
    final dir = await root();
    if (dir.existsSync()) await dir.delete(recursive: true);
    return const VoiceModelState.missing();
  }

  @override
  Stream<VoiceModelState> install() async* {
    final token = _cancel = CancelToken();
    try {
      await (await root()).create(recursive: true);
      final part = await _part();
      // Not `yield*`: its errors would skip the catches below.
      await for (final step in _download(part, token)) {
        yield step;
      }
      yield const VoiceModelState.installing();
      final folder = await _folder();
      final good = await _installInBackground(part.path, folder.path, spec);
      if (!good) {
        yield const VoiceModelState.missing(problem: VoiceModelProblem.badFile);
        return;
      }
      await _deleteOthers(folder);
      yield VoiceModelState.ready(folder.path);
    } on _WrongFile {
      yield const VoiceModelState.missing(problem: VoiceModelProblem.badFile);
    } on DioException catch (error) {
      if (token.isCancelled) {
        yield await _missing();
        return;
      }
      appLogger.w('Voice model download failed', error: error.type);
      if (error.response?.statusCode == 416) {
        // The server's file is shorter than the part we have: not our file.
        await (await _part()).delete();
        yield const VoiceModelState.missing(problem: VoiceModelProblem.badFile);
        return;
      }
      yield await _missing(VoiceModelProblem.network);
    } on FileSystemException catch (error) {
      appLogger.w('Voice model could not be written', error: error);
      yield await _missing(VoiceModelProblem.storage);
    } on IOException catch (error) {
      appLogger.w('Voice model download failed', error: error);
      yield await _missing(VoiceModelProblem.network);
    }
  }

  /// Fills [part] up to the full size, asking only for the rest when the
  /// server allows it.
  Stream<VoiceModelState> _download(File part, CancelToken token) async* {
    var have = part.existsSync() ? part.lengthSync() : 0;
    if (have > spec.bytes) {
      await part.delete();
      have = 0;
    }
    yield VoiceModelState.downloading(have);
    if (have == spec.bytes) return;

    final response = await _dio.get<ResponseBody>(
      spec.url,
      cancelToken: token,
      options: Options(
        responseType: ResponseType.stream,
        headers: {if (have > 0) 'range': 'bytes=$have-'},
      ),
    );
    final range = response.headers.value('content-range') ?? '';
    final resumes =
        response.statusCode == 206 && range.startsWith('bytes $have-');
    if (have > 0 && !resumes) have = 0;

    final file = await part.open(
      mode: have > 0 ? FileMode.append : FileMode.write,
    );
    try {
      var shown = have;
      await for (final chunk in response.data!.stream) {
        have += chunk.length;
        if (have > spec.bytes) break;
        await file.writeFrom(chunk);
        // About 100 steps are enough for a progress bar.
        if (have - shown >= spec.bytes ~/ 100) {
          shown = have;
          yield VoiceModelState.downloading(have);
        }
      }
    } finally {
      await file.close();
    }
    if (token.isCancelled) throw token.cancelError!;
    if (have > spec.bytes) {
      await part.delete();
      throw const _WrongFile();
    }
    if (have < spec.bytes) {
      throw DioException.connectionError(
        requestOptions: response.requestOptions,
        reason: 'The download stopped early',
      );
    }
  }

  /// Removes older versions and leftovers once [current] is installed.
  Future<void> _deleteOthers(Directory current) async {
    await for (final entry in (await root()).list()) {
      if (entry.uri.pathSegments.where((s) => s.isNotEmpty).last !=
          spec.folder) {
        await entry.delete(recursive: true);
      }
    }
  }
}

/// More bytes than the real file has.
class _WrongFile implements Exception {
  const _WrongFile();
}

bool _isComplete(String folder, VoiceModelSpec spec) => spec.files.every((f) {
  final file = File('$folder/$f');
  return file.existsSync() && file.lengthSync() > 0;
});

/// A function of its own, so the isolate receives these three values only.
Future<bool> _installInBackground(
  String zipPath,
  String target,
  VoiceModelSpec spec,
) => Isolate.run(() => _checkAndUnzip(zipPath, target, spec));

/// Checks the zip at [zipPath] and unzips it to [target]. False when it is
/// not the expected file; the zip is deleted in both cases. Runs in its own
/// isolate: it takes seconds on a slow phone.
Future<bool> _checkAndUnzip(
  String zipPath,
  String target,
  VoiceModelSpec spec,
) async {
  final zip = File(zipPath);
  final digest = await sha256.bind(zip.openRead()).first;
  if (zip.lengthSync() != spec.bytes || digest.toString() != spec.sha256) {
    await zip.delete();
    return false;
  }
  final temp = Directory('$target.tmp');
  if (temp.existsSync()) await temp.delete(recursive: true);
  try {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeStream(
        input,
        verify: true,
        throwOnError: true,
      );
      if (!archive.every((e) => isSafeZipEntry(e.name) && !e.isSymbolicLink)) {
        throw const FormatException('Unsafe path in the zip');
      }
      extractArchiveToDiskSync(
        archive,
        temp.path,
        throwOnError: true,
        maxSize: spec.maxUnzippedBytes,
      );
    } finally {
      await input.close();
    }
    // The zip holds one folder: that one is the model.
    final inside = temp.listSync().whereType<Directory>().toList();
    if (inside.length != 1 || !_isComplete(inside.single.path, spec)) {
      throw const FormatException('Not a voice model');
    }
    final folder = Directory(target);
    if (folder.existsSync()) await folder.delete(recursive: true);
    await inside.single.rename(target);
    await zip.delete();
    return true;
  } on FileSystemException {
    // A full phone, not a bad file: keep the zip for the next try.
    rethrow;
  } on Object {
    await zip.delete();
    return false;
  } finally {
    if (temp.existsSync()) await temp.delete(recursive: true);
  }
}

/// Whether a zip entry stays inside the folder it is unzipped to.
bool isSafeZipEntry(String name) {
  final path = name.replaceAll(r'\', '/');
  return path.isNotEmpty &&
      !path.startsWith('/') &&
      !path.contains(':') &&
      !path.split('/').contains('..');
}
