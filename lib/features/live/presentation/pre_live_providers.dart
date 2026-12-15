import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live/data/device_check_service.dart';
import 'package:souk_live/features/live/domain/rehearsal.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'pre_live_providers.g.dart';

/// The camera, microphone and network checks before a live (P4-06).
@riverpod
DeviceCheckService deviceCheckService(Ref ref) {
  final env = ref.watch(appEnvProvider);
  return env.usesFakeData
      ? FakeDeviceCheckService(useCamera: ref.watch(useDeviceCameraProvider))
      : DeviceCheckServiceImpl(
          serverUrl: env.supabaseUrl,
          anonKey: env.supabaseAnonKey,
        );
}

/// A private rehearsal of one live (scope 2.5). It reads the seller's
/// products once and then only changes its own copy on the phone: it calls
/// no repository, so nothing is reserved, ordered or sent.
@riverpod
class Rehearsal extends _$Rehearsal {
  @override
  RehearsalState build(String liveId, String sellerId) {
    final items =
        ref.watch(sellerItemsProvider(sellerId)).value ?? const <SellerItem>[];
    return startRehearsal(items);
  }

  /// Keeps the new rehearsal, or returns why the step was refused.
  RuleCode? _apply(Result<RehearsalState> result) {
    switch (result) {
      case Ok(:final value):
        state = value;
        return null;
      case Err(failure: RuleFailure(:final code)):
        return code;
      case Err():
        return RuleCode.notFound;
    }
  }

  RuleCode? pin(String itemId) => _apply(rehearsalPin(state, itemId));

  RuleCode? buy() => _apply(rehearsalBuy(state));

  RuleCode? startAuction(String itemId) =>
      _apply(rehearsalStartAuction(state, itemId, now: DateTime.now()));

  RuleCode? bid() => _apply(rehearsalBid(state, now: DateTime.now()));

  RuleCode? closeAuction() => _apply(rehearsalCloseAuction(state));
}
