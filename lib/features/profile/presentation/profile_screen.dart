import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The signed-in account, its role and sign out.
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
              leading: CircleAvatar(
                child: Text(user.displayName.characters.first),
              ),
              title: Text(user.displayName),
              subtitle: Text(
                [
                  if (user.isSeller)
                    l10n.profileRoleSeller
                  else
                    l10n.profileRoleBuyer,
                  ?user.city,
                ].join(' · '),
              ),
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
