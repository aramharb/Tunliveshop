import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/audience/domain/audience.dart';

part 'audience_providers.g.dart';

/// Who is watching the signed-in seller's live.
@riverpod
Stream<List<LiveViewer>> liveViewers(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(audienceRepositoryProvider)
      .watchViewers(liveId: liveId, sellerId: user.id);
}

/// When the signed-in viewer's mute in the live ends, or null.
@riverpod
Stream<DateTime?> myMute(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(audienceRepositoryProvider)
      .watchMyMute(liveId: liveId, userId: user.id);
}

/// The signed-in seller's blocked words.
@riverpod
Stream<List<String>> myBlockedWords(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(audienceRepositoryProvider).watchBlockedWords(user.id);
}

/// The live's newest poll with the signed-in viewer's vote.
@riverpod
Stream<LivePoll?> livePoll(Ref ref, String liveId) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(audienceRepositoryProvider)
      .watchPoll(liveId: liveId, userId: user.id);
}
