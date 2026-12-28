import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/live_room_style.dart';
import 'package:souk_live/features/analytics/presentation/live_stats_sheet.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Viewers, time on air and connection quality, over the seller's video.
class OnAirStats extends ConsumerWidget {
  const OnAirStats({required this.live, super.key});

  final LiveSession live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final quality = ref.watch(liveStreamServiceProvider(live.id)).quality;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        Chip(
          key: const Key('viewerCount'),
          avatar: const Icon(Icons.visibility, size: 18),
          label: Text(l10n.viewerCount(live.viewerCount)),
        ),
        if (live.startedAt case final startedAt?)
          ElapsedChip(key: const Key('elapsed'), since: startedAt),
        ActionChip(
          key: const Key('openLiveStats'),
          avatar: const Icon(Icons.insights, size: 18),
          label: Text(l10n.openLiveStats),
          onPressed: () => unawaited(showLiveStats(context, live.id)),
        ),
        ValueListenableBuilder<LinkQuality>(
          valueListenable: quality,
          builder: (context, value, _) => Tooltip(
            message: linkQualityLabel(l10n, value),
            child: Chip(
              key: const Key('linkQuality'),
              avatar: Icon(_qualityIcon(value), size: 18),
              label: Text(linkQualityLabel(l10n, value)),
            ),
          ),
        ),
      ],
    );
  }

  static IconData _qualityIcon(LinkQuality quality) => switch (quality) {
    LinkQuality.excellent || LinkQuality.good => Icons.signal_cellular_alt,
    LinkQuality.poor => Icons.signal_cellular_alt_1_bar,
    LinkQuality.lost => Icons.signal_cellular_connected_no_internet_0_bar,
    LinkQuality.unknown => Icons.signal_cellular_null,
  };
}

/// Time since [since], refreshed every second.
class ElapsedChip extends StatefulWidget {
  const ElapsedChip({required this.since, this.now = DateTime.now, super.key});

  final DateTime since;
  final DateTime Function() now;

  @override
  State<ElapsedChip> createState() => _ElapsedChipState();
}

class _ElapsedChipState extends State<ElapsedChip> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = formatElapsed(widget.now().difference(widget.since));
    return Semantics(
      label: AppLocalizations.of(context).elapsedLabel(time),
      excludeSemantics: true,
      child: Chip(
        avatar: const Icon(Icons.timer_outlined, size: 18),
        label: Text(time),
      ),
    );
  }
}

/// Mic, camera on/off, camera switch and face mask for the seller: one tall
/// see-through box in the side column over the video.
class BroadcastControlsBar extends ConsumerWidget {
  const BroadcastControlsBar({required this.liveId, super.key});

  static const double buttonSize = 44;

  final String liveId;

  /// Showing the face again cannot be undone for who is watching, so the
  /// seller confirms it (scope 18.4).
  static Future<bool> _confirmMaskOff(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.faceMaskOffConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmFaceMaskOff'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.faceMaskOff),
          ),
        ],
      ),
    );
    return sure ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controls = ref.watch(broadcastProvider(liveId));
    final notifier = ref.read(broadcastProvider(liveId).notifier);
    final maskSupported = ref.watch(faceMaskSupportedProvider).value ?? false;
    final st = LiveRoomStyle.of(context);
    // White when the state is not the usual one (mic off, camera off, mask on).
    final style = IconButton.styleFrom(
      foregroundColor: st.text,
      disabledForegroundColor: st.textMuted,
      fixedSize: const Size.square(buttonSize),
      minimumSize: const Size.square(buttonSize),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final selected = style.copyWith(
      backgroundColor: WidgetStatePropertyAll(st.actionFill),
      foregroundColor: WidgetStatePropertyAll(st.onActionFill),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: st.dock,
        borderRadius: BorderRadius.circular(st.railRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const Key('toggleMic'),
            tooltip: controls.micOn ? l10n.micOff : l10n.micOn,
            isSelected: !controls.micOn,
            style: controls.micOn ? style : selected,
            icon: Icon(controls.micOn ? Icons.mic : Icons.mic_off),
            onPressed: () => unawaited(notifier.toggleMic()),
          ),
          IconButton(
            key: const Key('toggleCamera'),
            tooltip: controls.cameraOn ? l10n.cameraOff : l10n.cameraOn,
            isSelected: !controls.cameraOn,
            style: controls.cameraOn ? style : selected,
            icon: Icon(controls.cameraOn ? Icons.videocam : Icons.videocam_off),
            onPressed: () => unawaited(notifier.toggleCamera()),
          ),
          IconButton(
            key: const Key('switchCamera'),
            tooltip: l10n.switchCamera,
            style: style,
            icon: const Icon(Icons.cameraswitch),
            onPressed: controls.cameraOn
                ? () => unawaited(notifier.switchCamera())
                : null,
          ),
          if (maskSupported)
            IconButton(
              key: const Key('toggleFaceMask'),
              tooltip: controls.faceMaskOn ? l10n.faceMaskOff : l10n.faceMaskOn,
              isSelected: controls.faceMaskOn,
              style: controls.faceMaskOn ? selected : style,
              icon: const Icon(Icons.theater_comedy),
              onPressed: () async {
                if (controls.faceMaskOn && !await _confirmMaskOff(context)) {
                  return;
                }
                if (context.mounted) await notifier.toggleFaceMask();
              },
            ),
        ],
      ),
    );
  }
}

/// Where messages sit on the seller's full-screen video: in the middle, but
/// clear of the chat in the lower half.
const Alignment _aboveTheChat = Alignment(0, -0.35);

/// A clear message over the video while the network is being recovered.
class ReconnectMessage extends StatelessWidget {
  const ReconnectMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: _aboveTheChat,
      child: Card(
        key: const Key('reconnectMessage'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(AppLocalizations.of(context).liveReconnecting),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown on the seller's screen while the camera is off.
class CameraOffNotice extends StatelessWidget {
  const CameraOffNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black87,
      child: Align(
        alignment: _aboveTheChat,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_off, color: Colors.white70, size: 40),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).cameraOffNotice,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
