import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer view of a live: the video, the item on show and "N7eb nechri".
class LiveRoomScreen extends ConsumerWidget {
  const LiveRoomScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref
        .watch(liveConnectionProvider(liveId, asSeller: false))
        .value;
    final live = ref.watch(liveProvider(liveId)).value;
    final ended = live?.status == LiveStatus.ended;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: LiveVideoView(liveId: liveId)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  live: live,
                  state: ended
                      ? const LiveEnded()
                      : connection ?? const LiveConnecting(),
                ),
                const Spacer(),
                if (!ended) _PinnedItemPanel(liveId: liveId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.live, required this.state});

  final LiveSession? live;
  final LiveConnectionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = live;
    final seller = current == null
        ? ''
        : ref.watch(userNameProvider(current.sellerId));
    return Row(
      children: [
        IconButton(
          color: Colors.white,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                current?.title ?? '',
                style: const TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
              if (seller.isNotEmpty)
                Text(
                  l10n.sellerBy(seller),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
            ],
          ),
        ),
        LiveStateBanner(state: state),
      ],
    );
  }
}

class _PinnedItemPanel extends ConsumerStatefulWidget {
  const _PinnedItemPanel({required this.liveId});

  final String liveId;

  @override
  ConsumerState<_PinnedItemPanel> createState() => _PinnedItemPanelState();
}

class _PinnedItemPanelState extends ConsumerState<_PinnedItemPanel> {
  bool _sending = false;

  Future<void> _requestBuy(SellerItem item) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    setState(() => _sending = true);
    // One id per tap: a network retry reuses it and is never counted twice.
    final request = LiveRequest(
      id: const Uuid().v4(),
      liveId: widget.liveId,
      buyerId: user.id,
      itemId: item.id,
      status: LiveRequestStatus.pending,
      createdAt: DateTime.now().toUtc(),
    );
    final result = await ref.read(requestRepositoryProvider).submit(request);
    if (!mounted) return;
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    final text = switch (result) {
      Ok() => l10n.requestSent,
      Err(:final failure) => failureText(l10n, failure),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(pinnedItemProvider(widget.liveId)).value;
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: item == null
            ? Text(l10n.requestNoPinned, textAlign: TextAlign.center)
            : Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.pinnedItemTitle,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          [
                            formatMillimes(item.priceMillimes),
                            ?item.size,
                            ?item.condition,
                          ].join(' · '),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    key: const Key('requestBuy'),
                    onPressed: _sending ? null : () => _requestBuy(item),
                    child: Text(l10n.requestBuy),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Shows the connection state in Arabizi (rule FE-12).
class LiveStateBanner extends StatelessWidget {
  const LiveStateBanner({required this.state, super.key});

  final LiveConnectionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (state) {
      LiveIdle() => null,
      LiveOnAir() => l10n.liveNowBadge,
      LiveConnecting() => l10n.liveConnecting,
      LiveReconnecting() => l10n.liveReconnecting,
      LiveEnded() => l10n.liveEnded,
      LiveFailed() => l10n.liveFailed,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Chip(label: Text(text)),
    );
  }
}
