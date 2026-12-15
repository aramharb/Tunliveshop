import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/purchases/data/fake_buyer_simulator.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

void main() {
  test('elapsed time reads mm:ss, then h:mm:ss', () {
    expect(formatElapsed(Duration.zero), '00:00');
    expect(formatElapsed(const Duration(minutes: 4, seconds: 7)), '04:07');
    expect(formatElapsed(const Duration(hours: 1, seconds: 5)), '1:00:05');
    expect(formatElapsed(const Duration(seconds: -3)), '00:00');
  });

  test('controls reach the stream; coming back keeps the camera off', () async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final container = ProviderContainer(
      overrides: [
        appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
        fakeBackendProvider.overrideWithValue(db),
        useDeviceCameraProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(broadcastProvider('l1'), (_, _) {});
    addTearDown(sub.close);
    final controls = container.read(broadcastProvider('l1').notifier);
    final service = container.read(
      liveStreamServiceProvider('l1'),
    ) as FakeLiveStreamService;

    await controls.toggleMic();
    expect(service.micMuted, isTrue);
    await controls.switchCamera();
    expect(service.frontCamera, isFalse);

    await controls.toggleCamera();
    expect(service.cameraMuted, isTrue);
    await controls.appHidden();
    await controls.appShown();
    expect(service.cameraMuted, isTrue, reason: 'seller left it off');

    await controls.toggleCamera();
    await controls.appHidden();
    expect(service.cameraMuted, isTrue);
    await controls.appShown();
    expect(service.cameraMuted, isFalse);
    expect(
      container.read(broadcastProvider('l1')),
      const BroadcastControls(micOn: false, frontCamera: false),
    );
  });

  test('fake viewers move but never go below zero', () async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.addLive(db.lives['l1']!.copyWith(viewerCount: 0));
    final simulator = FakeBuyerSimulator(
      db: db,
      purchases: FakePurchaseRepository(db),
      liveId: 'l1',
      random: Random(1),
    );
    for (var i = 0; i < 30; i++) {
      await simulator.tick();
      expect(db.lives['l1']!.viewerCount, greaterThanOrEqualTo(0));
    }
    expect(db.lives['l1']!.viewerCount, greaterThan(0));
  });
}
