import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/language_picker.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/shopping_mode.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';
import 'package:souk_live/features/discovery/presentation/lives_screen.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/following/presentation/followed_sellers.dart';
import 'package:souk_live/features/messages/presentation/message_providers.dart';
import 'package:souk_live/features/notifications/presentation/notification_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/score/presentation/profile_figures.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/seller_application/presentation/seller_application_providers.dart';
import 'package:souk_live/features/trust/presentation/trust_providers.dart';
import 'package:souk_live/features/trust/presentation/trust_sheet.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The signed-in account: picture, name, username, phone, role, links to
/// editing the profile and the delivery addresses, and sign out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;
    final env = ref.watch(appEnvProvider);
    final shopping = ref.watch(shoppingModeProvider);
    final application = ref.watch(mySellerApplicationProvider).value;
    final unread = ref.watch(unreadNotificationCountProvider);
    final unreadMessages = ref.watch(unreadConversationCountProvider);
    final frozen = ref.watch(myFreezeProvider).value?.isFrozen ?? false;
    final web = ref.watch(webDashboardProvider);
    // Following and saving belong to the buyer side (scope 14).
    final buying = !web && (shopping || !(user?.isSeller ?? false));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              key: const Key('profileHeader'),
              leading: CircleAvatar(
                backgroundImage: photoImage(user.avatarUrl),
                child: user.avatarUrl == null
                    ? Text(user.displayName.characters.first)
                    : null,
              ),
              title: Text(user.displayName),
              subtitle: Text(
                [
                  if (user.username != null) '@${user.username}',
                  if (user.isSeller)
                    l10n.profileRoleSeller
                  else
                    l10n.profileRoleBuyer,
                  if (user.phone != null) formatTunisianPhone(user.phone!),
                  ?user.city,
                ].join(' · '),
              ),
            ),
          if (user != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                8,
              ),
              child: ProfileFigures(userId: user.id),
            ),
          if (env.adminEnabled && (user?.isAdmin ?? false))
            ListTile(
              key: const Key('admin'),
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: Text(l10n.adminTitle),
              onTap: () => unawaited(context.push(AppRoutes.admin)),
            ),
          if (user != null && !user.isSeller) const _BoutiqueTile(),
          if (buying) ...[
            const FollowedSellers(),
            ListTile(
              key: const Key('saved'),
              leading: const Icon(Icons.bookmark_outline),
              title: Text(l10n.profileSaved),
              onTap: () => unawaited(context.push(AppRoutes.saved)),
            ),
            if (user != null)
              ListTile(
                key: const Key('clearHistory'),
                leading: const Icon(Icons.history),
                title: Text(l10n.clearHistoryTile),
                subtitle: Text(l10n.clearHistoryHint),
                onTap: () => unawaited(_clearHistory(context, ref, user.id)),
              ),
          ],
          ListTile(
            key: const Key('editProfile'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.profileEdit),
            onTap: () => unawaited(context.push(AppRoutes.editProfile)),
          ),
          ListTile(
            key: const Key('notifications'),
            leading: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            title: Text(l10n.notificationsTile),
            subtitle: unread > 0
                ? Text(l10n.notificationsUnread('$unread'))
                : null,
            onTap: () => unawaited(context.push(AppRoutes.notifications)),
          ),
          const TrustTile(),
          ListTile(
            key: const Key('loyalty'),
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(l10n.loyaltyTitle),
            onTap: () => unawaited(context.push(AppRoutes.loyalty)),
          ),
          ListTile(
            key: const Key('messages'),
            leading: Badge(
              isLabelVisible: unreadMessages > 0,
              label: Text('$unreadMessages'),
              child: const Icon(Icons.chat_bubble_outline),
            ),
            title: Text(l10n.messagesTitle),
            subtitle: unreadMessages > 0
                ? Text(l10n.messagesUnread('$unreadMessages'))
                : null,
            onTap: () => unawaited(context.push(AppRoutes.messages)),
          ),
          // No buyer side on the web dashboard (P4-08).
          if ((user?.isSeller ?? false) && !web)
            ListTile(
              key: Key(shopping ? 'switchToSelling' : 'switchToBuying'),
              leading: Icon(
                shopping
                    ? Icons.dashboard_outlined
                    : Icons.shopping_bag_outlined,
              ),
              title: Text(
                shopping ? l10n.switchToSelling : l10n.switchToBuying,
              ),
              onTap: () {
                ref
                    .read(shoppingModeProvider.notifier)
                    .set(shopping: !shopping);
                context.go(shopping ? AppRoutes.studio : AppRoutes.discovery);
              },
            ),
          if (user != null && !user.isSeller)
            ListTile(
              key: const Key('becomeSeller'),
              leading: const Icon(Icons.storefront_outlined),
              title: Text(l10n.sellerApplyTile),
              subtitle: Text(switch (application?.status) {
                ApplicationStatus.pending => l10n.sellerStatusPending,
                ApplicationStatus.refused => l10n.sellerStatusRefused,
                _ => l10n.sellerApplyTileHint,
              }),
              onTap: () => unawaited(context.push(AppRoutes.sellerApplication)),
            ),
          ListTile(
            key: const Key('accountSecurity'),
            leading: Icon(
              frozen ? Icons.lock_outline : Icons.shield_outlined,
              color: frozen ? Theme.of(context).colorScheme.error : null,
            ),
            title: Text(l10n.accountSecurityTile),
            subtitle: frozen ? Text(l10n.accountSecurityFrozenShort) : null,
            onTap: () => unawaited(context.push(AppRoutes.accountSecurity)),
          ),
          ListTile(
            key: const Key('addresses'),
            leading: const Icon(Icons.home_outlined),
            title: Text(l10n.addressesTitle),
            onTap: () => unawaited(context.push(AppRoutes.addresses)),
          ),
          const LanguageTile(),
          if (env.usesFakeData)
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: Text(l10n.mockModeNote),
            ),
          if (voiceTestBuild)
            ListTile(
              key: const Key('voiceTest'),
              leading: const Icon(Icons.record_voice_over_outlined),
              title: Text(l10n.voiceTestTitle),
              onTap: () => unawaited(context.push(AppRoutes.voiceTest)),
            ),
          const Divider(),
          ListTile(
            key: const Key('signOut'),
            leading: const Icon(Icons.logout),
            title: Text(l10n.signOut),
            onTap: () => unawaited(ref.read(authRepositoryProvider).signOut()),
          ),
        ],
      ),
    );
  }
}

/// "Habat haja lel bi3": the mini boutique of a buyer who is not a seller
/// (ADR 0022), with how many orders they received changed.
class _BoutiqueTile extends ConsumerWidget {
  const _BoutiqueTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unseen = ref.watch(unseenSellerOrdersProvider);
    return ListTile(
      key: const Key('boutique'),
      leading: Badge(
        isLabelVisible: unseen > 0,
        label: Text('$unseen', key: const Key('boutiqueBadge')),
        child: const Icon(Icons.sell_outlined),
      ),
      title: Text(l10n.miniShopSellTile),
      subtitle: unseen > 0 ? Text(l10n.ordersUnseen(unseen)) : null,
      onTap: () => unawaited(context.push(AppRoutes.boutique)),
    );
  }
}

/// Asks, then deletes the buyer's searches and views (P4-21): "Lik inti"
/// and the Live order then start again from bookmarks, purchases and
/// followed sellers.
Future<void> _clearHistory(
  BuildContext context,
  WidgetRef ref,
  String userId,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('clearHistoryDialog'),
      content: Text(l10n.clearHistoryConfirm),
      actions: [
        TextButton(
          key: const Key('clearHistoryCancel'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('clearHistoryConfirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (yes != true) return;
  final result = await ref
      .read(browsingRepositoryProvider)
      .clear(userId: userId);
  if (result case Err(:final failure)) {
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    return;
  }
  ref
    ..invalidate(forYouProductsProvider)
    ..invalidate(forYouProvider);
  // Buyers' items show there for what was searched (ADR 0022).
  if (ref.read(marketViewModelProvider.exists)) {
    unawaited(ref.read(marketViewModelProvider.notifier).refresh());
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.clearHistoryDone)));
}
