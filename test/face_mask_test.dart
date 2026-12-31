import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/device_check_service.dart';
import 'package:souk_live/features/live/data/face_mask_processor.dart';
import 'package:souk_live/features/live/data/face_mask_store.dart';
import 'package:souk_live/features/live/domain/face_mask.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';

import 'support/fake_camera.dart';

class _BrokenStore implements FaceMaskStore {
  @override
  Future<bool> read() => throw StateError('broken');

  @override
  Future<void> write({required bool on}) => throw StateError('broken');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the native words are read; an unknown one counts as failed', () {
    expect(FaceMaskState.fromWire('off'), FaceMaskState.off);
    expect(FaceMaskState.fromWire('masked'), FaceMaskState.masked);
    expect(FaceMaskState.fromWire('blurred'), FaceMaskState.failed);
    expect(FaceMaskState.fromWire('noFace'), FaceMaskState.noFace);
    expect(FaceMaskState.fromWire('failed'), FaceMaskState.failed);
    expect(FaceMaskState.fromWire('starting'), FaceMaskState.failed);
    expect(FaceMaskState.fromWire(null), FaceMaskState.failed);
  });

  group('processor', () {
    late FakeCamera camera;
    setUp(() => camera = FakeCamera());

    /// A published camera, like in a live.
    Future<LocalVideoTrack> publish(FaceMaskProcessor mask) async {
      final track = await FaceMaskProcessor.openAlone(
        () => LocalVideoTrack.createCameraTrack(
          CameraCaptureOptions(processor: mask),
        ),
      );
      track.transceiver = FakeTransceiver();
      await track.start();
      addTearDown(track.stop);
      return track;
    }

    test('is on the track from the start, on or off', () async {
      final off = FaceMaskProcessor();
      final track = await publish(off);
      expect(camera.log, ['open cam1', 'attach cam1 false']);
      expect(off.state.value, FaceMaskState.off);
      await track.stop();

      final on = FaceMaskProcessor(on: true);
      await publish(on);
      expect(camera.log.sublist(4), ['open cam2', 'attach cam2 true']);
      expect(on.state.value, FaceMaskState.starting);
      expect(camera.visible, {'cam2': true});
    });

    test('is put on the new track when the camera is switched', () async {
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      await track.setCameraPosition(CameraPosition.back);
      expect(camera.log, [
        'open cam1',
        'attach cam1 true',
        'close cam1',
        'open cam2',
        'attach cam2 true',
      ]);
      expect(camera.attached.map((a) => a['id']).toSet(), hasLength(1));

      // Also a second time, when LiveKit's options lost the processor.
      await track.setCameraPosition(CameraPosition.front);
      expect(camera.log.last, 'attach cam3 true');
    });

    test('follows the native states of its own id only', () async {
      final mask = FaceMaskProcessor(on: true);
      await publish(mask);
      final id = camera.attached.single['id'];

      await camera.report('someone-else', 'noFace');
      expect(mask.state.value, FaceMaskState.starting);
      await camera.report(id, 'masked');
      expect(mask.state.value, FaceMaskState.masked);
      expect(mask.failure, isNull);
      await camera.report(id, 'something-new');
      expect(mask.state.value, FaceMaskState.failed);
      expect(mask.failure, 'unknown');
      await camera.report(id, 'noFace');
      expect(mask.state.value, FaceMaskState.noFace);

      await mask.setOn(on: false);
      expect(camera.log.last, 'setOn false');
      expect(mask.state.value, FaceMaskState.off);
      // The native side reports changes only, so its last word is kept.
      await mask.setOn(on: true);
      expect(mask.state.value, FaceMaskState.noFace);
    });

    test('says why it stopped, and turning it on again tries again', () async {
      final mask = FaceMaskProcessor(on: true);
      await publish(mask);
      final id = camera.attached.single['id'];

      await camera.report(id, 'failed', reason: 'start, IOException: model');
      expect(mask.state.value, FaceMaskState.failed);
      expect(mask.failure, 'start, IOException: model');

      await mask.setOn(on: true);
      expect(camera.log.last, 'setOn true');
      await camera.report(id, 'masked');
      expect(mask.state.value, FaceMaskState.masked);
      expect(mask.failure, isNull);
    });

    test('stopping the camera takes the mask off it', () async {
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      final id = camera.attached.single['id'];
      await track.stop();
      expect(camera.log.sublist(2), ['close cam1', 'detach']);
      await camera.report(id, 'masked');
      expect(mask.state.value, FaceMaskState.starting);
    });

    test('a failed start gives no picture and does not throw', () async {
      camera.attachFails = true;
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      expect(track.mediaStreamTrack.enabled, isFalse);
      expect(camera.visible, {'cam1': false});
      expect(mask.state.value, FaceMaskState.failed);
      expect(mask.blocked, isTrue);
    });

    test('a failure while off matters only once it is turned on', () async {
      camera.attachFails = true;
      final mask = FaceMaskProcessor();
      await publish(mask);
      expect(camera.visible, {'cam1': true});
      expect(mask.state.value, FaceMaskState.off);

      await mask.setOn(on: true);
      await pumpEventQueue();
      expect(camera.visible, {'cam1': false});
      expect(mask.state.value, FaceMaskState.failed);
    });

    test('a failed camera switch sends no picture', () async {
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      camera.attachFails = true;
      await track.setCameraPosition(CameraPosition.back);
      expect(track.mediaStreamTrack.enabled, isFalse);
      expect(camera.visible, isEmpty);
      expect(mask.state.value, FaceMaskState.failed);
    });

    test('unmuting after a failure does not bring the face back', () async {
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      await track.mute();
      camera.attachFails = true;
      await track.reopenMasked(mask);
      expect(track.muted, isTrue);
      expect(camera.visible, isEmpty);

      // Not even when LiveKit unmutes by itself, asked by the server.
      await track.unmute();
      expect(camera.visible, isEmpty);
      expect(mask.state.value, FaceMaskState.failed);

      // Turned off by the seller, the camera opens again.
      await track.mute();
      await mask.setOn(on: false);
      expect(mask.state.value, FaceMaskState.off);
      await track.reopenMasked(mask);
      expect(track.muted, isFalse);
      expect(camera.visible.values, [true]);
    });

    test('unmuting with a working mask shows the masked camera', () async {
      final mask = FaceMaskProcessor(on: true);
      final track = await publish(mask);
      await track.mute();
      expect(camera.log, isNot(contains('detach')));
      await track.reopenMasked(mask);
      expect(track.muted, isFalse);
      expect(camera.log.last, 'attach cam2 true');
      expect(camera.visible, {'cam2': true});
      expect((track.transceiver! as FakeTransceiver).sender.sent, ['cam2']);
    });

    test('a second camera opens only after the first is closed', () async {
      // Two tracks on one camera would leave the second one unmasked.
      await publish(FaceMaskProcessor());
      await publish(FaceMaskProcessor(on: true));
      expect(camera.log, [
        'open cam1',
        'attach cam1 false',
        'close cam1',
        'detach',
        'open cam2',
        'attach cam2 true',
      ]);
    });

    test('only Android asks the phone', () async {
      expect(await FaceMaskProcessor.isSupported(), isTrue);
      camera.supported = false;
      expect(await FaceMaskProcessor.isSupported(), isFalse);

      camera.supported = true;
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(await FaceMaskProcessor.isSupported(), isFalse);
        final mask = FaceMaskProcessor();
        final track = await publish(mask);
        await track.stop();
        expect(camera.log, ['open cam1', 'close cam1']);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('saved choice', () {
    ProviderContainer newLaunch({FaceMaskStore? store}) {
      final db = FakeBackend(latency: Duration.zero);
      addTearDown(db.dispose);
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
          fakeBackendProvider.overrideWithValue(db),
          useDeviceCameraProvider.overrideWithValue(false),
          faceMaskSupportedProvider.overrideWith((ref) => true),
          if (store != null) faceMaskStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('off the first time, then remembered between launches', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final first = newLaunch();
      expect(await first.read(faceMaskChoiceProvider.future), isFalse);
      await first.read(faceMaskChoiceProvider.notifier).choose(on: true);
      expect(await first.read(faceMaskChoiceProvider.future), isTrue);

      final second = newLaunch();
      expect(await second.read(faceMaskChoiceProvider.future), isTrue);
      await second.read(faceMaskChoiceProvider.notifier).choose(on: false);
      expect(await newLaunch().read(faceMaskChoiceProvider.future), isFalse);
    });

    test('a choice that cannot be read counts as on', () async {
      final container = newLaunch(store: _BrokenStore());
      expect(await container.read(faceMaskChoiceProvider.future), isTrue);
    });

    test('the live and its controls start with the saved choice', () async {
      FlutterSecureStorage.setMockInitialValues({'face_mask_on': 'true'});
      final container = newLaunch();
      container.listen(broadcastProvider('l1'), (_, _) {});
      container.listen(liveStreamServiceProvider('l1'), (_, _) {});
      final service = container.read(liveStreamServiceProvider('l1'));
      await service.join(url: 'mock', token: 'mock', asSeller: true);
      expect(service.faceMask.value, FaceMaskState.masked);
      expect(container.read(broadcastProvider('l1')).faceMaskOn, isTrue);

      await container.read(broadcastProvider('l1').notifier).toggleFaceMask();
      expect(service.faceMask.value, FaceMaskState.off);
      expect(await container.read(faceMaskChoiceProvider.future), isFalse);
    });

    test('the camera check opens masked when the choice is on', () async {
      final camera = FakeCamera();
      final checks = FakeDeviceCheckService(useCamera: true);
      final test = await checks.openCamera(front: true, faceMaskOn: true);
      expect(camera.log, ['open cam1', 'attach cam1 true']);
      await test.preview!.stop();
    });
  });
}
