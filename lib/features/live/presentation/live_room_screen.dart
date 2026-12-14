import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Live room shell. The video area is isolated behind a [RepaintBoundary] so
/// chat and request updates never rebuild it (rule FE-13).
class LiveRoomScreen extends StatelessWidget {
  const LiveRoomScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: _VideoArea()),
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(child: LiveStateBanner(state: LiveConnecting())),
          ),
        ],
      ),
    );
  }
}

class _VideoArea extends StatelessWidget {
  const _VideoArea();

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.black);
}

/// Shows the connection state in Arabizi (rule FE-12).
class LiveStateBanner extends StatelessWidget {
  const LiveStateBanner({required this.state, super.key});

  final LiveConnectionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (state) {
      LiveIdle() => null,
      LiveOnAir() => l10n.liveNowBadge,
      LiveConnecting() => l10n.liveConnecting,
      LiveReconnecting() => l10n.liveReconnecting,
      LiveEnded() => l10n.liveEnded,
      LiveFailed() => l10n.liveFailed,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Chip(label: Text(text)),
    );
  }
}
