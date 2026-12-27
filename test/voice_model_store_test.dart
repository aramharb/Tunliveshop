import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/voice/data/voice_model_store_io.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';

/// A small zip with the same shape as the real one.
List<int> _zip({String extra = 'model/readme.txt', bool complete = true}) {
  final archive = Archive()
    ..addFile(ArchiveFile.string('model/graph/Gr.fst', 'graph' * 5000))
    ..addFile(ArchiveFile.string(extra, 'hello'));
  if (complete) {
    archive.addFile(ArchiveFile.string('model/am/final.onnx', 'x' * 100));
  }
  return ZipEncoder().encode(archive);
}

void main() {
  late Directory temp;
  late HttpServer server;
  late List<int> served;
  late VoiceModelStoreIo store;
  final ranges = <String?>[];

  /// What the server does with the next requests; then it serves the file.
  final next = <Future<void> Function(HttpRequest)>[];

  Future<void> serve(HttpRequest request) async {
    final range = request.headers.value('range');
    ranges.add(range);
    if (next.isNotEmpty) return next.removeAt(0)(request);
    final response = request.response;
    var from = 0;
    if (range != null) {
      from = int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)![1]!);
      response
        ..statusCode = 206
        ..headers.set(
          'content-range',
          'bytes $from-${served.length - 1}/${served.length}',
        );
    }
    response.add(served.sublist(from));
    await response.close();
  }

  /// Sends the first half and leaves the connection open. A raw socket: the
  /// server's own response holds small pieces back.
  Future<Socket> sendHalf(HttpRequest request) async {
    final socket = await request.response.detachSocket(writeHeaders: false);
    socket
      ..write('HTTP/1.1 200 OK\r\ncontent-length: ${served.length}\r\n\r\n')
      ..add(served.sublist(0, served.length ~/ 2));
    await socket.flush();
    // Let it arrive.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return socket;
  }

  Future<void> cut(HttpRequest request) async =>
      (await sendHalf(request)).destroy();

  VoiceModelStoreIo storeFor(List<int> zip, {String? hash, int? bytes}) =>
      VoiceModelStoreIo(
        root: () async => Directory('${temp.path}/voice'),
        mobileData: () async => false,
        spec: VoiceModelSpec(
          folder: 'v2',
          url: 'http://localhost:${server.port}/model.zip',
          bytes: bytes ?? zip.length,
          sha256: hash ?? sha256.convert(zip).toString(),
          files: const ['graph/Gr.fst', 'am/final.onnx'],
          maxUnzippedBytes: 100000,
        ),
      );

  List<String> left() {
    final folder = Directory('${temp.path}/voice');
    return !folder.existsSync()
        ? []
        : [for (final e in folder.listSync()) e.uri.pathSegments]
              .map((s) => s.where((p) => p.isNotEmpty).last)
              .toList();
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('voice_store');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) => unawaited(serve(r).catchError((Object _) {})));
    ranges.clear();
    next.clear();
    served = _zip();
    store = storeFor(served);
  });

  tearDown(() async {
    await server.close(force: true);
    await temp.delete(recursive: true);
  });

  test('downloads, checks, unzips and cleans up', () async {
    await Directory('${temp.path}/voice/v1').create(recursive: true);
    expect(await store.check(), const VoiceModelState.missing());
    final steps = await store.install().toList();
    expect(steps.first, const VoiceModelState.downloading(0));
    expect(steps[steps.length - 2], const VoiceModelState.installing());
    final ready = steps.last as VoiceModelReady;
    expect(File('${ready.path}/graph/Gr.fst').lengthSync(), 25000);
    // The zip and the older version are gone.
    expect(left(), ['v2']);
    expect(await store.check(), ready);
    expect(await store.delete(), const VoiceModelState.missing());
    expect(left(), isEmpty);
  });

  test('a file with another checksum is deleted and never loaded', () async {
    store = storeFor(served, hash: 'ab' * 32);
    expect(
      (await store.install().toList()).last,
      const VoiceModelState.missing(problem: VoiceModelProblem.badFile),
    );
    expect(left(), isEmpty);
    expect(await store.check(), const VoiceModelState.missing());
  });

  test('a file longer than expected is refused', () async {
    store = storeFor(served, bytes: served.length - 1);
    expect(
      (await store.install().toList()).last,
      const VoiceModelState.missing(problem: VoiceModelProblem.badFile),
    );
    expect(left(), isEmpty);
  });

  test('after a cut, a retry asks only for the rest', () async {
    next.add(cut);
    final stopped = (await store.install().toList()).last as VoiceModelMissing;
    expect(stopped.problem, VoiceModelProblem.network);
    expect(stopped.partBytes, served.length ~/ 2);

    expect((await store.install().toList()).last, isA<VoiceModelReady>());
    expect(ranges, [null, 'bytes=${served.length ~/ 2}-']);
  });

  test('starts again when the server cannot resume', () async {
    next
      ..add(cut)
      ..add((request) async {
        // 200 and the whole file, whatever was asked.
        request.response.add(served);
        await request.response.close();
      });
    await store.install().drain<void>();
    expect((await store.install().toList()).last, isA<VoiceModelReady>());
  });

  test('cancel keeps the part and is not a problem', () async {
    final half = Completer<Socket>();
    next.add((request) async => half.complete(await sendHalf(request)));
    final steps = store.install().toList();
    final socket = await half.future;
    store.cancel();
    final last = (await steps).last as VoiceModelMissing;
    expect(last.problem, isNull);
    expect(last.partBytes, served.length ~/ 2);
    socket.destroy();
    expect((await store.install().toList()).last, isA<VoiceModelReady>());
  });

  test('a server error is a network problem', () async {
    next.add((request) async {
      request.response.statusCode = 503;
      await request.response.close();
    });
    expect(
      (await store.install().toList()).last,
      const VoiceModelState.missing(problem: VoiceModelProblem.network),
    );
  });

  test('a zip that writes outside its folder is refused', () async {
    served = _zip(extra: '../../evil.txt');
    store = storeFor(served);
    expect(
      (await store.install().toList()).last,
      const VoiceModelState.missing(problem: VoiceModelProblem.badFile),
    );
    expect(File('${temp.path}/evil.txt').existsSync(), isFalse);
    expect(left(), isEmpty);
  });

  test('a zip without all the model files is refused', () async {
    served = _zip(complete: false);
    store = storeFor(served);
    expect(
      (await store.install().toList()).last,
      const VoiceModelState.missing(problem: VoiceModelProblem.badFile),
    );
    expect(left(), isEmpty);
  });

  test('safe and unsafe zip entries', () {
    expect(isSafeZipEntry('model/am/final.onnx'), isTrue);
    expect(isSafeZipEntry('model/a..b'), isTrue);
    for (final bad in ['../x', 'a/../../x', r'a\..\x', '/etc/x', 'C:/x', '']) {
      expect(isSafeZipEntry(bad), isFalse, reason: bad);
    }
  });

  test('the real model is the one of ADR 0019', () {
    expect(frenchVoiceModel.bytes, 31227798);
    expect(
      frenchVoiceModel.sha256,
      'dc3d056d9ab90e0a38e713188de7d533c27b1ff6a689d1da1b7d20870e5769e5',
    );
    expect(Uri.parse(frenchVoiceModel.url).scheme, 'https');
  });
}
