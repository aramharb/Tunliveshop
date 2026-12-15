import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';

part 'message_providers.g.dart';

@riverpod
Stream<List<Conversation>> myConversations(Ref ref) {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return Stream.value(const []);
  return ref.watch(messageRepositoryProvider).watchConversations(me);
}

/// Conversations with a message the person has not opened.
@riverpod
int unreadConversationCount(Ref ref) {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return 0;
  final all = ref.watch(myConversationsProvider).value ?? const [];
  return all.where((c) => c.unreadFor(me)).length;
}

@riverpod
Stream<List<DirectMessage>> thread(Ref ref, String otherId) {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return Stream.value(const []);
  return ref.watch(messageRepositoryProvider).watchThread(me, otherId);
}

@riverpod
Stream<String> personName(Ref ref, String userId) =>
    ref.watch(messageRepositoryProvider).watchName(userId);

@riverpod
Stream<bool> iBlocked(Ref ref, String otherId) {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return Stream.value(false);
  return ref.watch(messageRepositoryProvider).watchBlocked(me, otherId);
}
