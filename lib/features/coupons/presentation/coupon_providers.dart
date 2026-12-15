import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';

part 'coupon_providers.g.dart';

/// The signed-in seller's discount codes, newest first.
@riverpod
Stream<List<Coupon>> myCoupons(Ref ref) {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return Stream.value(const []);
  return ref.watch(couponRepositoryProvider).watchMine(me);
}
