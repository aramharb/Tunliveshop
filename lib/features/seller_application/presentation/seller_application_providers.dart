import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';

part 'seller_application_providers.g.dart';

/// The signed-in user's latest seller application (P2-08).
@riverpod
Stream<SellerApplication?> mySellerApplication(Ref ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(null);
  return ref.watch(sellerApplicationRepositoryProvider).watchLatest(userId);
}
