import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/chat/presentation/chat_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// How long a winner stays in the middle of the live.
const Duration winnerShowTime = Duration(seconds: 3);

/// The big confirmation in the middle of a live when someone gets a
/// product: a round initial, their name and "rba7 el enchère!" or "chra
/// #012!" (2026-12-17, from the owner's reference picture). Everyone in the
/// live sees it, for [winnerShowTime]; only events that arrive while the
/// screen is open show, never older ones. It lets taps through.
class LiveWinnerOverlay extends ConsumerStatefulWidget {
  const LiveWinnerOverlay({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<LiveWinnerOverlay> createState() => _LiveWinnerOverlayState();
}

class _LiveWinnerOverlayState extends ConsumerState<LiveWinnerOverlay> {
  /// Event ids seen before or while the screen was open.
  final Set<String> _seen = {};
  bool _primed = false;
  ChatMessage? _shown;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    ref.listenManual(liveChatProvider(widget.liveId), (_, next) {
      if (next.value case final chat?) _onChat(chat);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _onChat(LiveChat chat) {
    final events = [
      for (final m in chat.messages)
        if (m.kind == ChatKind.auctionWon || m.kind == ChatKind.purchase) m,
    ];
    if (!_primed) {
      // What was already there when the buyer came in is old news.
      _primed = true;
      _seen.addAll(events.map((m) => m.id));
      return;
    }
    final fresh = [
      for (final m in events)
        if (_seen.add(m.id)) m,
    ];
    if (fresh.isEmpty) return;
    // An auction win outranks a Buy Now pressed at the same moment.
    final pick = fresh.lastWhere(
      (m) => m.kind == ChatKind.auctionWon,
      orElse: () => fresh.last,
    );
    _hide?.cancel();
    setState(() => _shown = pick);
    _hide = Timer(winnerShowTime, () {
      if (mounted) setState(() => _shown = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(animation),
            child: child,
          ),
        ),
        child: shown == null
            ? const SizedBox.shrink()
            : _Winner(key: ValueKey(shown.id), event: shown),
      ),
    );
  }
}

class _Winner extends StatelessWidget {
  const _Winner({required this.event, super.key});

  final ChatMessage event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = event.authorName;
    final line = event.kind == ChatKind.auctionWon
        ? l10n.liveWinnerAuction
        : l10n.liveWinnerBought(
            event.itemCode == null ? '' : formatProductCode(event.itemCode!),
          );
    const shadow = [Shadow(blurRadius: 8, color: Colors.black87)];
    return Column(
      key: const Key('liveWinner'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 132,
          height: 132,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [BoxShadow(blurRadius: 24, color: Colors.black45)],
          ),
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 64,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            name,
            key: const Key('liveWinnerName'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              shadows: shadow,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          line,
          key: const Key('liveWinnerLine'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            shadows: shadow,
          ),
        ),
      ],
    );
  }
}
