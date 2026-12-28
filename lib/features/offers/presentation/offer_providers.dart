import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';

part 'offer_providers.g.dart';

/// The signed-in person's offers in the live (all of them for its seller),
/// newest first.
@riverpod
Stream<List<PriceOffer>> liveOffers(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(offerRepositoryProvider)
      .watchForLive(liveId: liveId, userId: user.id);
}

/// Offers made outside a live between the signed-in person and [otherId],
/// for the cards in their thread (ADR 0021).
@riverpod
Stream<List<PriceOffer>> directOffers(Ref ref, String otherId) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(offerRepositoryProvider)
      .watchDirect(userId: userId, otherId: otherId);
}
