import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The video area of a live. Kept behind a [RepaintBoundary] by its parent so
/// request and chat updates never rebuild it (FE-13).
class LiveVideoView extends ConsumerWidget {
  const LiveVideoView({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(liveStreamServiceProvider(liveId));
    return ValueListenableBuilder<VideoTrack?>(
      valueListenable: service.video,
      builder: (context, track, _) {
        if (track == null) return const _NoVideo();
        // The default mirror mode mirrors only the seller's own front camera.
        return VideoTrackRenderer(track, fit: VideoViewFit.cover);
      },
    );
  }
}

class _NoVideo extends StatelessWidget {
  const _NoVideo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_off, color: Colors.white54, size: 48),
            const SizedBox(height: 8),
            Text(
              l10n.simulatedLive,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
