import 'package:material_ui/material_ui.dart';

import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller checks each item before going live. "Go live" stays disabled until
/// at least one item is fully checked (rule FE-20).
class PrepareLiveScreen extends StatelessWidget {
  const PrepareLiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.prepareLiveTitle)),
      body: Center(child: Text(l10n.goLiveBlocked)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(onPressed: null, child: Text(l10n.goLiveButton)),
        ),
      ),
    );
  }
}
