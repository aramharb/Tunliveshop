import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/score/domain/score.dart';

part 'score_providers.g.dart';

/// The public figures of [userId] (scope 18.7).
@riverpod
Stream<ProfileScore> profileScore(Ref ref, String userId) =>
    ref.watch(scoreRepositoryProvider).watchProfileScore(userId);

/// Whether the signed-in person already has an open report on [sellerId].
@riverpod
Stream<bool> hasOpenReport(Ref ref, String sellerId) {
  final me = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (me == null) return Stream.value(false);
  return ref
      .watch(scoreRepositoryProvider)
      .watchHasOpenReport(reporterId: me, sellerId: sellerId);
}
