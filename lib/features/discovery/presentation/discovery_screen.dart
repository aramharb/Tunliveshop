import 'package:material_ui/material_ui.dart';

import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer home: search and filter across lives. Data wiring comes with the
/// discovery repository (server-side, paginated search: rule FE-22).
class DiscoveryScreen extends StatelessWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoveryTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              hintText: l10n.discoverySearchHint,
              leading: const Icon(Icons.search),
            ),
          ),
          Expanded(child: Center(child: Text(l10n.discoveryEmpty))),
        ],
      ),
    );
  }
}
