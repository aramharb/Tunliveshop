import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/messages/presentation/message_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The person's conversations, newest first (P3-04).
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final conversations = ref.watch(myConversationsProvider);
    final all = conversations.value ?? const <Conversation>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messagesTitle)),
      body: me == null || conversations.isLoading && all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : all.isEmpty
          ? Center(
              child: Text(l10n.messagesEmpty, key: const Key('messagesEmpty')),
            )
          : ListView(
              children: [
                for (final c in all) _ConversationTile(me: me, conversation: c),
              ],
            ),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.me, required this.conversation});

  final String me;
  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = conversation.otherOf(me);
    final name = ref.watch(personNameProvider(other)).value ?? '';
    final unread = conversation.unreadFor(me);
    final bold = unread ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return ListTile(
      key: Key('conversation-$other'),
      leading: CircleAvatar(
        child: Text(name.isEmpty ? '?' : name.characters.first),
      ),
      title: Text(name, style: bold),
      subtitle: Text(
        conversation.lastPreview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: bold,
      ),
      trailing: unread ? Badge(key: Key('unread-$other'), smallSize: 10) : null,
      onTap: () => unawaited(context.push(AppRoutes.threadWith(other))),
    );
  }
}
