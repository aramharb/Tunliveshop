import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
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
          ListTile(
            key: const Key('editProfile'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.profileEdit),
            onTap: () => unawaited(context.push(AppRoutes.editProfile)),
          ),
          ListTile(
            key: const Key('myOrders'),
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.profileMyOrders),
            onTap: () => unawaited(context.push(AppRoutes.myOrders)),
          ),
          ListTile(
            key: const Key('addresses'),
            leading: const Icon(Icons.home_outlined),
            title: Text(l10n.addressesTitle),
            onTap: () => unawaited(context.push(AppRoutes.addresses)),
          ),
          if (env.usesFakeData)
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: Text(l10n.mockModeNote),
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
