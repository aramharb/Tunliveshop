import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';

part 'loyalty_providers.g.dart';

/// The signed-in buyer's points history, newest first.
@riverpod
Stream<List<LoyaltyEntry>> myLoyaltyEntries(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(loyaltyRepositoryProvider).watchEntries(user.id);
}

/// The signed-in buyer's personal reward codes.
@riverpod
Stream<List<Coupon>> myRewardCodes(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(couponRepositoryProvider).watchMyRewards(user.id);
}

/// The signed-in seller's program.
@riverpod
Stream<LoyaltyProgram?> myLoyaltyProgram(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(loyaltyRepositoryProvider).watchProgram(user.id);
}

/// The signed-in seller's returning-buyer numbers.
@riverpod
Stream<SellerLoyaltyStats> myLoyaltyStats(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) {
    return Stream.value((
      buyers: 0,
      returningBuyers: 0,
      orders: 0,
      returningOrders: 0,
    ));
  }
  return ref.watch(loyaltyRepositoryProvider).watchStats(user.id);
}
