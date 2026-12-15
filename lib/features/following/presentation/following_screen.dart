import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer's Following tab (scope 14). Following sellers comes with P3-01;
/// until then it points to Discover.
class FollowingScreen extends StatelessWidget {
  const FollowingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navFollowing)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_outline, size: 48),
              const SizedBox(height: 12),
              Text(l10n.followingEmpty, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('followingDiscover'),
                onPressed: () => context.go(AppRoutes.discover),
                child: Text(l10n.navDiscover),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
