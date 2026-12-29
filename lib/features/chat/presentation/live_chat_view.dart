import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/chat/presentation/chat_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The chat lines with the pinned message on top (scope 2.12, 3.4). Over the
/// video the text is white; the seller can pin a typed line with a long press.
class LiveChatList extends ConsumerStatefulWidget {
  const LiveChatList({
    required this.liveId,
    required this.asSeller,
    this.onVideo = false,
    this.scrollable = true,
    super.key,
  });

  final String liveId;
  final bool asSeller;
  final bool onVideo;

  /// False in the Live tab's swipe feed: an up or down swipe over the
  /// comments moves to another live, and the newest lines stay in view.
  final bool scrollable;

  @override
  ConsumerState<LiveChatList> createState() => _LiveChatListState();
}

/// The seller can also filter the chat (questions, buyers) and hide a
/// comment with the same long press (P3-10).
class _LiveChatListState extends ConsumerState<LiveChatList> {
  ChatFilter _filter = ChatFilter.all;

  String get liveId => widget.liveId;

  Future<void> _pin(String? messageId) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(chatRepositoryProvider)
        .pinMessage(callerId: user.id, liveId: liveId, messageId: messageId);
    if (result case Err(:final failure)) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(l10n, failure))),
      );
    }
  }

  Future<void> _hide(ChatMessage message) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(audienceRepositoryProvider)
        .hideMessage(
          sellerId: user.id,
          messageId: message.id,
          hidden: !message.hidden,
        );
    if (result case Err(:final failure)) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(l10n, failure))),
      );
    }
  }

  Future<void> _actions(ChatMessage message) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!message.hidden)
              ListTile(
                key: const Key('pinMessage'),
                leading: const Icon(Icons.push_pin),
                title: Text(l10n.pinMessage),
                onTap: () => Navigator.of(context).pop('pin'),
              ),
            if (message.kind == ChatKind.comment)
              ListTile(
                key: Key(message.hidden ? 'showMessage' : 'hideMessage'),
                leading: Icon(
                  message.hidden ? Icons.visibility : Icons.visibility_off,
                ),
                title: Text(
                  message.hidden ? l10n.showMessage : l10n.hideMessage,
                ),
                onTap: () => Navigator.of(context).pop('hide'),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'pin':
        await _pin(message.id);
      case 'hide':
        await _hide(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asSeller = widget.asSeller;
    final onVideo = widget.onVideo;
    final chat = ref.watch(liveChatProvider(liveId)).value ?? const LiveChat();
    final viewerId = ref.watch(currentUserProvider).value?.id;
    final buyerIds = asSeller && _filter == ChatFilter.buyers
        ? <String>{
            for (final p
                in ref.watch(livePurchasesProvider(liveId)).value ??
                    const <Purchase>[])
              p.buyerId,
          }
        : const <String>{};
    final lines = filterChat(
      [
        for (final m in chat.messages)
          if (showsTo(m, viewerId: viewerId, asSeller: asSeller)) m,
      ],
      _filter,
      buyerIds,
    );
    final textColor = onVideo ? Colors.white : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chat.pinned case final pinned?)
          Card(
            key: const Key('pinnedMessage'),
            margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.push_pin, size: 18),
              title: Text(pinned.body),
              subtitle: Text('${l10n.chatPinned} · ${pinned.authorName}'),
              trailing: asSeller
                  ? IconButton(
                      key: const Key('unpinMessage'),
                      tooltip: l10n.unpinMessage,
                      icon: const Icon(Icons.close),
                      onPressed: () => unawaited(_pin(null)),
                    )
                  : null,
            ),
          ),
        if (asSeller)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                // The reaction total shares the row, to keep the chat tall.
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ReactionTotal(liveId: liveId),
                ),
                for (final f in ChatFilter.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      key: Key('chatFilter-${f.name}'),
                      label: Text(switch (f) {
                        ChatFilter.all => l10n.chatFilterAll,
                        ChatFilter.questions => l10n.chatFilterQuestions,
                        ChatFilter.buyers => l10n.chatFilterBuyers,
                      }),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: lines.isEmpty
              ? Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l10n.chatEmpty,
                      style: TextStyle(color: textColor),
                    ),
                  ),
                )
              : ListView.builder(
                  key: const Key('chatList'),
                  // Newest at the bottom, next to the input.
                  reverse: true,
                  physics: widget.scrollable
                      ? null
                      : const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: lines.length,
                  itemBuilder: (context, i) {
                    final message = lines[lines.length - 1 - i];
                    return _ChatLine(
                      key: Key('chat-${message.id}'),
                      message: message,
                      onVideo: onVideo,
                      onLongPress: asSeller && message.isTyped
                          ? () => unawaited(_actions(message))
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ChatLine extends StatelessWidget {
  const _ChatLine({
    required this.message,
    required this.onVideo,
    this.onLongPress,
    super.key,
  });

  final ChatMessage message;
  final bool onVideo;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final base = TextStyle(
      color: onVideo ? Colors.white : null,
      shadows: onVideo
          ? const [Shadow(blurRadius: 3, color: Colors.black54)]
          : null,
    );
    final code = message.itemCode == null
        ? ''
        : formatProductCode(message.itemCode!);
    final amount = message.amountMillimes == null
        ? ''
        : formatMillimes(message.amountMillimes!);
    final Widget text = switch (message.kind) {
      // Over the video: a round initial, the name above the comment.
      ChatKind.comment || ChatKind.seller when onVideo => _VideoComment(
        message: message,
        base: base,
      ),
      ChatKind.comment || ChatKind.seller => Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${message.authorName} ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (message.kind == ChatKind.seller)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  key: const Key('sellerBadge'),
                  margin: const EdgeInsetsDirectional.only(end: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n.chatSellerBadge,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            TextSpan(text: message.body),
          ],
        ),
        style: base,
      ),
      ChatKind.purchase => Text(
        l10n.chatEventPurchase(message.authorName, code),
        style: base.copyWith(fontStyle: FontStyle.italic),
      ),
      ChatKind.bid => Text(
        l10n.chatEventBid(message.authorName, amount),
        style: base.copyWith(fontStyle: FontStyle.italic),
      ),
      ChatKind.auctionWon => Text(
        l10n.chatEventWon(code, message.authorName, amount),
        style: base.copyWith(fontWeight: FontWeight.bold),
      ),
    };
    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: message.hidden
            ? Opacity(
                opacity: 0.5,
                child: Row(
                  children: [
                    Expanded(child: text),
                    Text(
                      l10n.hiddenLabel,
                      key: const Key('hiddenLabel'),
                      style: base.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              )
            : text,
      ),
    );
  }
}

/// A comment over the video, like the live-selling apps: a round initial
/// and the name in grey above the text in white.
class _VideoComment extends StatelessWidget {
  const _VideoComment({required this.message, required this.base});

  final ChatMessage message;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = message.authorName;
    final seller = message.kind == ChatKind.seller;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: seller ? AppTheme.live : Colors.white24,
          foregroundColor: Colors.white,
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: base.copyWith(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  if (seller)
                    Container(
                      key: const Key('sellerBadge'),
                      margin: const EdgeInsetsDirectional.only(start: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.live,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        l10n.chatSellerBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                message.body,
                style: base.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The comment box and the reaction buttons.
class ChatInput extends ConsumerStatefulWidget {
  const ChatInput({required this.liveId, this.onVideo = false, super.key});

  final String liveId;
  final bool onVideo;

  @override
  ConsumerState<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends ConsumerState<ChatInput> {
  static const _uuid = Uuid();
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _tell(AppFailure failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failureText(AppLocalizations.of(context), failure)),
      ),
    );
  }

  Future<void> _send() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null || _sending) return;
    if (validateComment(_text.text) case Err(:final failure)) {
      _tell(failure);
      return;
    }
    setState(() => _sending = true);
    final result = await ref
        .read(chatRepositoryProvider)
        .sendComment(
          messageId: _uuid.v4(),
          liveId: widget.liveId,
          authorId: user.id,
          text: _text.text,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case Ok():
        _text.clear();
      case Err(:final failure):
        _tell(failure);
    }
  }

  Future<void> _react(Reaction reaction) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(chatRepositoryProvider)
        .react(liveId: widget.liveId, userId: user.id, reaction: reaction);
    if (result case Err(:final failure) when mounted) _tell(failure);
  }

  /// Over the video: a clear pill with the send arrow inside, then one
  /// round quick reaction (a long press opens the other reactions).
  Widget _videoInput(AppLocalizations l10n) {
    const pill = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
      borderSide: BorderSide(color: Colors.white54),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 0, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('chatInput'),
              controller: _text,
              maxLength: maxCommentLength,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => unawaited(_send()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.chatHint,
                hintStyle: const TextStyle(color: Colors.white70),
                counterText: '',
                isDense: true,
                filled: true,
                fillColor: Colors.black26,
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  16,
                  12,
                  4,
                  12,
                ),
                border: pill,
                enabledBorder: pill,
                focusedBorder: pill.copyWith(
                  borderSide: const BorderSide(color: Colors.white),
                ),
                suffixIcon: IconButton(
                  key: const Key('chatSend'),
                  tooltip: l10n.chatSend,
                  color: Colors.white,
                  icon: const Icon(Icons.send, size: 20),
                  onPressed: _sending ? null : () => unawaited(_send()),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black26,
              border: Border.fromBorderSide(BorderSide(color: Colors.white54)),
            ),
            child: IconButton(
              key: const Key('react-heart'),
              tooltip: l10n.react,
              padding: EdgeInsets.zero,
              icon: Text(
                reactionEmoji(Reaction.heart),
                style: const TextStyle(fontSize: 20),
              ),
              onPressed: () => unawaited(_react(Reaction.heart)),
            ),
          ),
          PopupMenuButton<Reaction>(
            key: const Key('moreReactions'),
            tooltip: l10n.moreReactions,
            iconColor: Colors.white,
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add_reaction_outlined, size: 20),
            onSelected: (r) => unawaited(_react(r)),
            itemBuilder: (context) => [
              for (final r in Reaction.values.skip(1))
                PopupMenuItem(
                  key: Key('react-${r.name}'),
                  value: r,
                  child: Text(reactionEmoji(r)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iconColor = widget.onVideo ? Colors.white : null;
    if (widget.onVideo) return _videoInput(l10n);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('chatInput'),
              controller: _text,
              maxLength: maxCommentLength,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => unawaited(_send()),
              decoration: InputDecoration(
                hintText: l10n.chatHint,
                counterText: '',
                isDense: true,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: const OutlineInputBorder(),
                contentPadding: AppSpacing.hintFieldDense,
              ),
            ),
          ),
          IconButton(
            key: const Key('chatSend'),
            tooltip: l10n.chatSend,
            color: iconColor,
            icon: const Icon(Icons.send),
            onPressed: _sending ? null : () => unawaited(_send()),
          ),
          IconButton(
            key: const Key('react-heart'),
            tooltip: l10n.react,
            icon: Text(reactionEmoji(Reaction.heart)),
            onPressed: () => unawaited(_react(Reaction.heart)),
          ),
          PopupMenuButton<Reaction>(
            key: const Key('moreReactions'),
            tooltip: l10n.moreReactions,
            iconColor: iconColor,
            icon: const Icon(Icons.add_reaction_outlined),
            onSelected: (r) => unawaited(_react(r)),
            itemBuilder: (context) => [
              for (final r in Reaction.values.skip(1))
                PopupMenuItem(
                  key: Key('react-${r.name}'),
                  value: r,
                  child: Text(reactionEmoji(r)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The live's reaction total, for the seller.
class ReactionTotal extends ConsumerWidget {
  const ReactionTotal({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      liveChatProvider(liveId).select((c) => c.value?.reactionCount ?? 0),
    );
    return Chip(
      key: const Key('reactionTotal'),
      avatar: Text(reactionEmoji(Reaction.heart)),
      label: Text(AppLocalizations.of(context).reactionTotal(count)),
    );
  }
}

/// Reactions float up the side of the video as they arrive. Reactions sent
/// before the screen opened are not replayed.
class ReactionLayer extends ConsumerStatefulWidget {
  const ReactionLayer({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<ReactionLayer> createState() => _ReactionLayerState();
}

class _ReactionLayerState extends ConsumerState<ReactionLayer> {
  /// At most this many float at once, so a burst stays light.
  static const _maxFloating = 6;
  final _random = Random();
  final List<({int seq, Reaction reaction, double x})> _floating = [];
  int? _lastSeq;

  @override
  void initState() {
    super.initState();
    ref.listenManual(liveChatProvider(widget.liveId), (_, next) {
      if (next.value case final chat?) _onChat(chat);
    }, fireImmediately: true);
  }

  void _onChat(LiveChat chat) {
    final recent = chat.recentReactions;
    final latest = recent.isEmpty ? 0 : recent.last.seq;
    final last = _lastSeq;
    _lastSeq = max(latest, last ?? 0);
    if (last == null) return;
    final fresh = recent.where((e) => e.seq > last).toList();
    if (fresh.isEmpty) return;
    setState(() {
      for (final e in fresh.reversed.take(_maxFloating)) {
        if (_floating.length >= _maxFloating) _floating.removeAt(0);
        _floating.add((
          seq: e.seq,
          reaction: e.reaction,
          x: _random.nextDouble() * 40,
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          for (final f in _floating)
            _FloatingEmoji(
              key: ValueKey(f.seq),
              emoji: reactionEmoji(f.reaction),
              right: 16 + f.x,
              onDone: () =>
                  setState(() => _floating.removeWhere((e) => e.seq == f.seq)),
            ),
        ],
      ),
    );
  }
}

class _FloatingEmoji extends StatelessWidget {
  const _FloatingEmoji({
    required this.emoji,
    required this.right,
    required this.onDone,
    super.key,
  });

  final String emoji;
  final double right;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1600),
      onEnd: onDone,
      // On the side of the action buttons, which is the left in Arabic.
      builder: (context, t, child) => PositionedDirectional(
        end: right,
        bottom: 120 + 220 * t,
        child: Opacity(opacity: 1 - t, child: child),
      ),
      child: Text(
        emoji,
        key: const Key('floatingReaction'),
        style: const TextStyle(fontSize: 28),
      ),
    );
  }
}
