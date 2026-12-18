import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

part 'trust_providers.g.dart';

/// The signed-in person's standing, or null when signed out.
@riverpod
Stream<MyTrust?> myTrust(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(trustRepositoryProvider).watchMyTrust(user.id);
}

/// The signed-in person's latest hacked-account report, or null.
@riverpod
Stream<AccountFreeze?> myFreeze(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(trustRepositoryProvider).watchMyFreeze(user.id);
}
