import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The web dashboard is for sellers (P4-08). A buyer who signs in on the web
/// is sent to the phone apps.
class WebSellersOnlyScreen extends ConsumerWidget {
  const WebSellersOnlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_android, size: 56),
                const SizedBox(height: 16),
                Text(
                  l10n.webSellersOnly,
                  key: const Key('webSellersOnly'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                OutlinedButton(
                  key: const Key('webSignOut'),
                  onPressed: () =>
                      unawaited(ref.read(authRepositoryProvider).signOut()),
                  child: Text(l10n.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
