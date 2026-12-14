import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/data/live_stream_service.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/live_requests/presentation/request_tile.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller on air: camera, the item on show and the request queue.
class SellerLiveScreen extends ConsumerStatefulWidget {
  const SellerLiveScreen({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<SellerLiveScreen> createState() => _SellerLiveScreenState();
}

class _SellerLiveScreenState extends ConsumerState<SellerLiveScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(_setWakelock(on: true));
    // Mute, never unpublish, the camera in the background (FE-16).
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_service.setCameraMuted(muted: true)),
      onShow: () => unawaited(_service.setCameraMuted(muted: false)),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_setWakelock(on: false));
    super.dispose();
  }

  LiveStreamService get _service =>
      ref.read(liveStreamServiceProvider(widget.liveId));

  static Future<void> _setWakelock({required bool on}) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Object catch (error) {
      appLogger.w('Wakelock unavailable', error: error);
    }
  }

  Future<void> _endLive() async {
    final result = await ref
        .read(liveRepositoryProvider)
        .endLive(widget.liveId);
    if (!mounted) return;
    switch (result) {
      case Ok():
        context.go(AppRoutes.studio);
      case Err(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(widget.liveId)).value;
    final onAir = live?.status == LiveStatus.live;
    final connection = ref
        .watch(liveConnectionProvider(widget.liveId, asSeller: true))
        .value;
    // Fake buyers run only while this screen is open and the live is on.
    if (onAir) ref.watch(fakeBuyerSimulatorProvider(widget.liveId));

    return Scaffold(
      appBar: AppBar(
        title: Text(live?.title ?? '', overflow: TextOverflow.ellipsis),
        actions: [
          if (onAir)
            TextButton(
              key: const Key('endLive'),
              onPressed: () => unawaited(_endLive()),
              child: Text(l10n.endLiveButton),
            ),
        ],
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: LiveVideoView(liveId: widget.liveId)),
                Align(
                  alignment: Alignment.topRight,
                  child: LiveStateBanner(
                    state: onAir
                        ? connection ?? const LiveConnecting()
                        : const LiveEnded(),
                  ),
                ),
              ],
            ),
          ),
          if (onAir) _PinRow(liveId: widget.liveId),
          Expanded(child: _RequestQueue(liveId: widget.liveId)),
        ],
      ),
    );
  }
}

/// Fully checked items; tapping one shows it to buyers.
class _PinRow extends ConsumerWidget {
  const _PinRow({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final checks = ref.watch(liveChecksProvider(liveId)).value ?? [];
    final pinned = ref.watch(pinnedItemProvider(liveId)).value;
    final checkedIds = checks
        .where((c) => c.isComplete)
        .map((c) => c.itemId)
        .toList();
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final id in checkedIds)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PinChip(
                liveId: liveId,
                itemId: id,
                pinned: pinned?.id == id,
                l10n: l10n,
              ),
            ),
        ],
      ),
    );
  }
}

class _PinChip extends ConsumerWidget {
  const _PinChip({
    required this.liveId,
    required this.itemId,
    required this.pinned,
    required this.l10n,
  });

  final String liveId;
  final String itemId;
  final bool pinned;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemProvider(itemId)).value;
    return ChoiceChip(
      avatar: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
      label: Text(item?.title ?? ''),
      tooltip: pinned ? l10n.pinnedLabel : l10n.pinButton,
      selected: pinned,
      onSelected: (_) => unawaited(
        ref
            .read(liveRepositoryProvider)
            .pinItem(liveId: liveId, itemId: itemId)
            .then((result) {
              if (result case Err(:final failure) when context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failureText(l10n, failure))),
                );
              }
            }),
      ),
    );
  }
}

class _RequestQueue extends ConsumerWidget {
  const _RequestQueue({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final requests = ref.watch(liveRequestsProvider(liveId)).value ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            '${l10n.requestQueueTitle} (${requests.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: requests.isEmpty
              ? Center(child: Text(l10n.requestQueueEmpty))
              : ListView.builder(
                  key: const Key('requestQueue'),
                  // Newest first, so the seller sees new requests at once.
                  itemCount: requests.length,
                  itemBuilder: (context, i) =>
                      RequestTile(request: requests[requests.length - 1 - i]),
                ),
        ),
      ],
    );
  }
}
