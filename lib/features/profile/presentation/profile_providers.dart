import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';

part 'profile_providers.g.dart';

/// The signed-in user's addresses, the default first. Empty when signed out.
@riverpod
Stream<List<DeliveryAddress>> myAddresses(Ref ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(const []);
  return ref.watch(profileRepositoryProvider).watchAddresses(userId);
}
