import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/data/fake_live_sync.dart';
import 'package:souk_live/features/live/data/live_sync_engine.dart';
import 'package:souk_live/features/live/data/live_stream_service.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_giveaway.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/purchases/data/fake_buyer_simulator.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'live_providers.g.dart';

/// False in widget tests, where no camera plugin exists.
@Riverpod(keepAlive: true)
bool useDeviceCamera(Ref ref) => true;

/// How often a fake buyer presses Buy in mock mode.
@Riverpod(keepAlive: true)
Duration fakeBuyerInterval(Ref ref) => const Duration(seconds: 5);

/// The camera and starting quality the pre-live check chose for a live
/// (P4-06). Kept until the app closes so the live screen can read it.
@Riverpod(keepAlive: true)
class LiveCapture extends _$LiveCapture {
  @override
  CaptureChoice build(String liveId) => defaultCapture;

  // A setter would hide the record; the check screen calls this.
  // ignore: use_setters_to_change_properties
  void choose(CaptureChoice choice) => state = choice;
}

/// One stream connection per live screen, closed when the screen goes.
@riverpod
LiveStreamService liveStreamService(Ref ref, String liveId) {
  final capture = ref.read(liveCaptureProvider(liveId));
  final faceMaskOn = ref.read(faceMaskChoiceProvider.future);
  final service = ref.watch(appEnvProvider).usesFakeData
      ? FakeLiveStreamService(
          useCamera: ref.watch(useDeviceCameraProvider),
          frontCamera: capture.front,
          faceMaskOn: faceMaskOn,
        )
      : LiveKitStreamService(capture: capture, faceMaskOn: faceMaskOn);
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
}

/// Joins the live and reports the connection state (FE-12).
@riverpod
Stream<LiveConnectionState> liveConnection(
  Ref ref,
  String liveId, {
  required bool asSeller,
}) {
  final env = ref.watch(appEnvProvider);
  final service = ref.watch(liveStreamServiceProvider(liveId));
  final controller = StreamController<LiveConnectionState>();
  final sub = service.states.listen(controller.add);
  ref.onDispose(() {
    unawaited(sub.cancel());
    unawaited(controller.close());
  });
  if (env.usesFakeData) {
    unawaited(service.join(url: 'mock', token: 'mock', asSeller: asSeller));
  } else {
    // The token comes from the `livekit-token` Edge Function (Milestone 4).
    controller.add(const LiveFailed('backend-not-wired'));
  }
  return controller.stream;
}

/// The live as this phone sees it over the data channel, resynced after
/// every dropped connection (scope 4.2). In mock mode the fake backend plays
/// the server and sends the events.
@riverpod
Stream<LiveState> liveSync(Ref ref, String liveId) {
  final service = ref.watch(liveStreamServiceProvider(liveId));
  final sync = LiveSync(
    liveId: liveId,
    source: ref.watch(liveSnapshotSourceProvider),
  );
  // Buffers until the provider listens, so the first snapshot is not lost.
  final out = StreamController<LiveState>();
  final subs = [
    sync.states.listen(out.add),
    service.events.listen(sync.onEvent),
    service.states.listen(sync.onConnection),
  ];
  FakeLiveEventFeed? feed;
  if (ref.watch(appEnvProvider).usesFakeData &&
      service is FakeLiveStreamService) {
    feed = FakeLiveEventFeed(
      db: ref.watch(fakeBackendProvider),
      liveId: liveId,
      service: service,
    )..start();
  }
  ref.onDispose(() {
    for (final s in subs) {
      unawaited(s.cancel());
    }
    unawaited(feed?.stop());
    unawaited(sync.dispose());
    unawaited(out.close());
  });
  unawaited(sync.resync());
  return out.stream;
}

@riverpod
Stream<LiveSession?> live(Ref ref, String liveId) =>
    ref.watch(liveRepositoryProvider).watchLive(liveId);

@riverpod
Stream<List<SellerItem>> sellerItems(Ref ref, String sellerId) =>
    ref.watch(itemRepositoryProvider).watchSellerItems(sellerId);

@riverpod
Stream<List<LiveSession>> sellerLives(Ref ref, String sellerId) =>
    ref.watch(liveRepositoryProvider).watchSellerLives(sellerId);

@riverpod
Future<SellerItem?> item(Ref ref, String itemId) =>
    ref.watch(itemRepositoryProvider).getItem(itemId);

/// The item the seller is showing right now, if any.
@riverpod
Stream<SellerItem?> pinnedItem(Ref ref, String liveId) {
  final items = ref.watch(itemRepositoryProvider);
  return ref
      .watch(liveRepositoryProvider)
      .watchPinnedItem(liveId)
      .asyncMap((id) => id == null ? null : items.getItem(id));
}

@riverpod
Stream<List<Purchase>> livePurchases(Ref ref, String liveId) =>
    ref.watch(purchaseRepositoryProvider).watchForLive(liveId);

@riverpod
Stream<List<Purchase>> openPurchasesForSeller(Ref ref, String sellerId) =>
    ref.watch(purchaseRepositoryProvider).watchOpenForSeller(sellerId);

@riverpod
Stream<List<Purchase>> myPurchasesInLive(
  Ref ref, {
  required String buyerId,
  required String liveId,
}) => ref
    .watch(purchaseRepositoryProvider)
    .watchBuyerInLive(buyerId: buyerId, liveId: liveId);

/// Mock mode only: fake buyers press Buy while the seller's live screen is
/// open.
@riverpod
FakeBuyerSimulator? fakeBuyerSimulator(Ref ref, String liveId) {
  if (!ref.watch(appEnvProvider).usesFakeData) return null;
  final simulator = FakeBuyerSimulator(
    db: ref.watch(fakeBackendProvider),
    purchases: ref.watch(purchaseRepositoryProvider),
    liveId: liveId,
    interval: ref.watch(fakeBuyerIntervalProvider),
  )..start();
  ref.onDispose(simulator.stop);
  return simulator;
}

/// The seller's mic, camera, camera side and face mask for one live
/// (scope 2.6 and 18.4). Every
/// change goes to the stream; the app going to the background only mutes the
/// camera for a moment and keeps the seller's own choice.
@riverpod
class Broadcast extends _$Broadcast {
  @override
  BroadcastControls build(String liveId) {
    ref.listen(faceMaskChoiceProvider, (_, next) {
      if (next.value case final on?) state = state.copyWith(faceMaskOn: on);
    });
    return BroadcastControls(
      frontCamera: ref.read(liveCaptureProvider(liveId)).front,
      faceMaskOn: ref.read(faceMaskChoiceProvider).value ?? false,
    );
  }

  LiveStreamService get _service => ref.read(liveStreamServiceProvider(liveId));

  Future<void> toggleMic() async {
    state = state.copyWith(micOn: !state.micOn);
    await _service.setMicMuted(muted: !state.micOn);
  }

  Future<void> toggleCamera() async {
    state = state.copyWith(cameraOn: !state.cameraOn);
    await _service.setCameraMuted(muted: !state.cameraOn);
  }

  Future<void> switchCamera() async {
    state = state.copyWith(frontCamera: !state.frontCamera);
    await _service.switchCamera(toFront: state.frontCamera);
  }

  /// Turned on at once. The screen asks before turning it off (scope 18.4).
  Future<void> toggleFaceMask() async {
    // Never before the saved choice has reached the camera.
    await ref.read(faceMaskChoiceProvider.future);
    if (!ref.mounted) return;
    final on = !state.faceMaskOn;
    state = state.copyWith(faceMaskOn: on);
    await Future.wait([
      _service.setFaceMask(on: on),
      ref.read(faceMaskChoiceProvider.notifier).choose(on: on),
    ]);
  }

  /// App to the background: mute, never unpublish (FE-16).
  Future<void> appHidden() => _service.setCameraMuted(muted: true);

  /// Back on screen: the camera comes back only if the seller left it on.
  Future<void> appShown() async {
    if (state.cameraOn) await _service.setCameraMuted(muted: false);
  }
}

/// How many buyers bookmarked the live; null unless the signed-in user is
/// its seller (P4-07).
@riverpod
Stream<int?> interestedCount(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(liveRepositoryProvider)
      .watchInterestedCount(callerId: user.id, liveId: liveId);
}

/// The giveaway on show in a live, for its two slots in the live room.
/// Always none for now: giveaways wait on the owner's legal check (P3-08).
@riverpod
Stream<GiveawayTeaser?> liveGiveaway(Ref ref, String liveId) =>
    Stream.value(null);
