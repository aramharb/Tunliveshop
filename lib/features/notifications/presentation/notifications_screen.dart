import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/notifications/presentation/notification_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The notification list and the switches for what to hear about (P2-10).
/// Opening the screen marks everything read.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    final userId = ref.read(currentUserProvider).value?.id;
    if (userId != null) {
      unawaited(ref.read(notificationRepositoryProvider).markAllRead(userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(myNotificationsProvider);
    final prefs =
        ref.watch(myNotificationPrefsProvider).value ??
        const NotificationPrefs();
    final isSeller = ref.watch(currentUserProvider).value?.isSeller ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: ListView(
        children: [
          ...switch (items) {
            AsyncData(:final value) when value.isEmpty => [
              ListTile(
                key: const Key('notificationsEmpty'),
                title: Text(l10n.notificationsEmpty),
              ),
            ],
            AsyncData(:final value) => [
              for (final n in value) _NotificationTile(n),
            ],
            AsyncError() => [ListTile(title: Text(l10n.networkError))],
            _ => [const LinearProgressIndicator()],
          },
          const Divider(),
          ListTile(title: Text(l10n.notificationPrefsTitle)),
          for (final group in NotificationGroup.values)
            if (group != NotificationGroup.selling || isSeller)
              SwitchListTile(
                key: Key('pref-${group.name}'),
                title: Text(_groupLabel(l10n, group)),
                value: prefs.isOn(group),
                onChanged: (on) => _save(prefs.set(group, on: on)),
              ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            subtitle: Text(l10n.notificationPushNote),
          ),
        ],
      ),
    );
  }

  void _save(NotificationPrefs prefs) {
    final userId = ref.read(currentUserProvider).value?.id;
    if (userId == null) return;
    unawaited(
      ref.read(notificationRepositoryProvider).savePrefs(userId, prefs),
    );
  }
}

String _groupLabel(AppLocalizations l10n, NotificationGroup g) => switch (g) {
  NotificationGroup.lives => l10n.notificationGroupLives,
  NotificationGroup.auctions => l10n.notificationGroupAuctions,
  NotificationGroup.orders => l10n.notificationGroupOrders,
  NotificationGroup.selling => l10n.notificationGroupSelling,
  NotificationGroup.messages => l10n.notificationGroupMessages,
};

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.n);

  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final target = notificationTarget(n);
    return ListTile(
      key: Key('notification-${n.id}'),
      leading: Icon(_icon(n.kind)),
      title: Text(notificationText(l10n, n)),
      subtitle: Text(DateFormat('d/M HH:mm').format(n.createdAt)),
      onTap: target == null ? null : () => unawaited(context.push(target)),
    );
  }
}

IconData _icon(NotificationKind kind) => switch (kind) {
  NotificationKind.followedLive => Icons.live_tv,
  NotificationKind.liveScheduled => Icons.event_outlined,
  NotificationKind.liveReminder => Icons.alarm,
  NotificationKind.purchaseConfirmed => Icons.shopping_bag_outlined,
  NotificationKind.outbid => Icons.trending_up,
  NotificationKind.auctionWon => Icons.emoji_events_outlined,
  NotificationKind.orderUpdate => Icons.local_shipping_outlined,
  NotificationKind.requestUpdate => Icons.support_agent,
  NotificationKind.lowStock => Icons.inventory_2_outlined,
  NotificationKind.applicationReviewed => Icons.verified_outlined,
  NotificationKind.reviewReceived => Icons.star_outline,
  NotificationKind.messageReceived => Icons.chat_bubble_outline,
  NotificationKind.offerReceived ||
  NotificationKind.offerAnswered => Icons.local_offer_outlined,
  NotificationKind.loyaltyReward => Icons.card_giftcard,
};

String _str(AppNotification n, String key) => '${n.data[key] ?? ''}';

/// The planned start, in the phone's time.
String _when(AppNotification n) => switch (n.data['scheduled_at']) {
  final String v when DateTime.tryParse(v) != null => DateFormat(
    'd/M HH:mm',
  ).format(DateTime.parse(v).toLocal()),
  _ => '',
};

String _amount(AppNotification n) => switch (n.data['amount_millimes']) {
  final num v => formatMillimes(v.toInt()),
  _ => '',
};

/// The words for one notification, written from its kind and data.
String notificationText(AppLocalizations l10n, AppNotification n) =>
    switch (n.kind) {
      NotificationKind.followedLive => l10n.notifFollowedLive(_str(n, 'title')),
      NotificationKind.liveScheduled => l10n.notifLiveScheduled(
        _str(n, 'title'),
        _when(n),
      ),
      NotificationKind.liveReminder => l10n.notifLiveReminder(_str(n, 'title')),
      NotificationKind.purchaseConfirmed => l10n.notifPurchaseConfirmed(
        _amount(n),
      ),
      NotificationKind.outbid => l10n.notifOutbid(_amount(n)),
      NotificationKind.auctionWon => l10n.notifAuctionWon(_amount(n)),
      NotificationKind.orderUpdate => l10n.notifOrderUpdate(_str(n, 'number')),
      NotificationKind.requestUpdate => l10n.notifRequestUpdate,
      NotificationKind.lowStock => l10n.notifLowStock(
        _str(n, 'title'),
        _str(n, 'stock'),
      ),
      NotificationKind.messageReceived => l10n.notifMessage(
        _str(n, 'from_name'),
        _str(n, 'preview'),
      ),
      NotificationKind.reviewReceived => l10n.notifReviewReceived(
        _str(n, 'stars'),
        _str(n, 'number'),
      ),
      NotificationKind.offerReceived => l10n.notifOfferReceived(
        _amount(n),
        _str(n, 'title'),
      ),
      NotificationKind.offerAnswered => switch (_str(n, 'status')) {
        'countered' => l10n.notifOfferCountered(_amount(n), _str(n, 'title')),
        'accepted' => l10n.notifOfferAccepted(_str(n, 'title'), _amount(n)),
        _ => l10n.notifOfferRejected(_str(n, 'title')),
      },
      NotificationKind.loyaltyReward => l10n.notifLoyaltyReward(
        _str(n, 'shop'),
        _str(n, 'code'),
      ),
      NotificationKind.applicationReviewed =>
        _str(n, 'status') == 'approved'
            ? l10n.notifApplicationApproved
            : l10n.notifApplicationRefused,
    };

/// Where a tap goes, or null when there is nothing to open.
String? notificationTarget(AppNotification n) {
  final live = n.data['live_id'];
  final order = n.data['order_id'];
  final toSeller = n.data['to_seller'] == true;
  return switch (n.kind) {
    NotificationKind.offerAnswered when toSeller && live is String =>
      AppRoutes.sellerLiveFor(live),
    NotificationKind.followedLive ||
    NotificationKind.offerAnswered ||
    NotificationKind.purchaseConfirmed ||
    NotificationKind.outbid ||
    NotificationKind.auctionWon when live is String => AppRoutes.liveRoomFor(
      live,
    ),
    NotificationKind.orderUpdate ||
    NotificationKind.requestUpdate when toSeller => AppRoutes.sellerOrders,
    NotificationKind.orderUpdate || NotificationKind.requestUpdate
        when order is String =>
      AppRoutes.orderFor(order),
    NotificationKind.lowStock => AppRoutes.inventory,
    NotificationKind.loyaltyReward => AppRoutes.loyalty,
    NotificationKind.offerReceived when live is String =>
      AppRoutes.sellerLiveFor(live),
    NotificationKind.applicationReviewed => AppRoutes.sellerApplication,
    NotificationKind.messageReceived when n.data['from_id'] is String =>
      AppRoutes.threadWith(n.data['from_id']! as String),
    NotificationKind.liveScheduled || NotificationKind.liveReminder
        when n.data['seller_id'] is String =>
      AppRoutes.shopFor(n.data['seller_id']! as String),
    NotificationKind.reviewReceived when n.data['seller_id'] is String =>
      AppRoutes.shopFor(n.data['seller_id']! as String),
    _ => null,
  };
}
