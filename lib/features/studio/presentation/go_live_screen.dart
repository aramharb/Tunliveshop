import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller's Go Live tab (scope 14): their lives, and a new one. A scheduled
/// live opens its preparation, a live one the broadcast.
class GoLiveScreen extends ConsumerWidget {
  const GoLiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seller = ref.watch(currentUserProvider).value;
    if (seller == null) return const SizedBox.shrink();
    final lives = ref.watch(sellerLivesProvider(seller.id)).value ?? [];
    final theme = Theme.of(context);
    final web = ref.watch(webDashboardProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studioMyLives)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newLive'),
        onPressed: () => unawaited(context.push(AppRoutes.newLive)),
        icon: const Icon(Icons.add),
        label: Text(l10n.studioNewLive),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (lives.isEmpty)
            ListTile(title: Text(l10n.studioNoLives))
          else
            for (final live in lives)
              ListTile(
                key: Key('studioLive-${live.id}'),
                leading: Icon(
                  switch (live.status) {
                    LiveStatus.live => Icons.videocam,
                    LiveStatus.scheduled => Icons.schedule,
                    LiveStatus.ended => Icons.check,
                    LiveStatus.cancelled => Icons.block,
                  },
                  color: live.status == LiveStatus.live
                      ? theme.colorScheme.primary
                      : null,
                ),
                title: Text(live.title),
                subtitle: Text(
                  [
                    categoryLabel(l10n, live.category),
                    switch (live.status) {
                      LiveStatus.live => l10n.liveNowBadge,
                      LiveStatus.scheduled => l10n.upcomingBadge,
                      LiveStatus.ended => l10n.liveEnded,
                      LiveStatus.cancelled => l10n.liveCancelled,
                    },
                    if (live.status == LiveStatus.scheduled &&
                        live.scheduledAt != null)
                      DateFormat('dd/MM HH:mm').format(live.scheduledAt!),
                    if (live.productIds.isNotEmpty)
                      l10n.liveProducts(live.productIds.length),
                    if (live.repeatWeekly &&
                        live.status == LiveStatus.scheduled)
                      l10n.liveWeekly,
                  ].join(' · '),
                ),
                onTap: switch (live.status) {
                  LiveStatus.scheduled => () => unawaited(
                    context.push(AppRoutes.prepareLiveFor(live.id)),
                  ),
                  // The browser has no camera role: controls only (P4-08).
                  LiveStatus.live when web => () => unawaited(
                    context.push(AppRoutes.sellerControlFor(live.id)),
                  ),
                  LiveStatus.live => () => unawaited(
                    _openOnAir(context, live.id),
                  ),
                  LiveStatus.ended => () => unawaited(
                    context.push(AppRoutes.liveSummaryFor(live.id)),
                  ),
                  LiveStatus.cancelled => null,
                },
                trailing: live.status == LiveStatus.scheduled
                    ? _ScheduledLiveMenu(live: live)
                    : null,
              ),
        ],
      ),
    );
  }
}

/// Edit, reschedule or cancel a live that has not started (scope 2.4).
class _ScheduledLiveMenu extends ConsumerWidget {
  const _ScheduledLiveMenu({required this.live});

  final LiveSession live;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.liveCancelConfirm),
        content: Text(
          live.repeatWeekly
              ? '${live.title}\n\n${l10n.liveCancelStopsSeries}'
              : live.title,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmCancelLive'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.liveCancel),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .cancelLive(callerId: live.sellerId, liveId: live.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.liveCancelled,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: Key('liveMenu-${live.id}'),
      onSelected: (choice) => unawaited(
        choice == 'edit'
            ? context.push(AppRoutes.editLiveFor(live.id))
            : _cancel(context, ref),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.liveEdit)),
        PopupMenuItem(value: 'cancel', child: Text(l10n.liveCancel)),
      ],
    );
  }
}

/// A live on air opens on this phone as the camera, or as a second phone
/// with the controls only (P4-04).
Future<void> _openOnAir(BuildContext context, String liveId) async {
  final l10n = AppLocalizations.of(context);
  final route = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('openCamera'),
            leading: const Icon(Icons.videocam),
            title: Text(l10n.openCamera),
            subtitle: Text(l10n.openCameraHelp),
            onTap: () =>
                Navigator.of(context).pop(AppRoutes.sellerLiveFor(liveId)),
          ),
          ListTile(
            key: const Key('openControls'),
            leading: const Icon(Icons.settings_remote),
            title: Text(l10n.openControls),
            subtitle: Text(l10n.openControlsHelp),
            onTap: () =>
                Navigator.of(context).pop(AppRoutes.sellerControlFor(liveId)),
          ),
        ],
      ),
    ),
  );
  if (route != null && context.mounted) await context.push(route);
}
