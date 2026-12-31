import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/data/face_mask_processor.dart';
import 'package:souk_live/features/live/domain/broadcast.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/domain/pre_live_check.dart';
import 'package:souk_live/features/live/presentation/face_mask_providers.dart';
import 'package:souk_live/features/live/presentation/face_mask_status.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/pre_live_providers.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The test before going live (scope 2.5): camera preview with front or
/// back camera, microphone, connection quality, products, and a warning on a
/// weak network. Nothing here is broadcast; the live starts only on the
/// seller's press.
class PreLiveCheckScreen extends ConsumerStatefulWidget {
  const PreLiveCheckScreen({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<PreLiveCheckScreen> createState() => _PreLiveCheckState();
}

class _PreLiveCheckState extends ConsumerState<PreLiveCheckScreen> {
  bool _front = true;
  CheckState _camera = CheckState.checking;
  CheckState _mic = CheckState.checking;
  LinkQuality _quality = LinkQuality.unknown;
  LocalVideoTrack? _preview;
  FaceMask? _mask;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _front = ref.read(liveCaptureProvider(widget.liveId)).front;
    unawaited(_runChecks());
  }

  @override
  void dispose() {
    unawaited(_preview?.stop());
    super.dispose();
  }

  Future<void> _runChecks() async {
    setState(() {
      _camera = CheckState.checking;
      _mic = CheckState.checking;
      _quality = LinkQuality.unknown;
    });
    await _openCamera();
    final service = ref.read(deviceCheckServiceProvider);
    final mic = await service.testMic();
    final probe = await service.probeNetwork();
    if (!mounted) return;
    setState(() {
      _mic = mic ? CheckState.ok : CheckState.failed;
      _quality = qualityFromProbe(probe);
    });
  }

  Future<void> _openCamera() async {
    final old = _preview;
    _preview = null;
    await old?.stop();
    if (!mounted) return;
    // Known before the camera opens, so the first picture is masked.
    final maskOn = await ref.read(faceMaskChoiceProvider.future);
    if (!mounted) return;
    final test = await ref
        .read(deviceCheckServiceProvider)
        .openCamera(front: _front, faceMaskOn: maskOn);
    if (!mounted) {
      await test.preview?.stop();
      return;
    }
    // The seller may have changed it while the camera was opening.
    final wanted = ref.read(faceMaskChoiceProvider).value ?? maskOn;
    if (wanted != maskOn) await test.mask?.setOn(on: wanted);
    if (!mounted) {
      await test.preview?.stop();
      return;
    }
    setState(() {
      _preview = test.preview;
      _mask = test.mask;
      _camera = test.works ? CheckState.ok : CheckState.failed;
    });
  }

  Future<void> _switchCamera() async {
    setState(() => _front = !_front);
    await _openCamera();
  }

  /// Nobody is watching yet, so no question is asked (scope 18.4).
  Future<void> _toggleMask() async {
    final on = !await ref.read(faceMaskChoiceProvider.future);
    if (!mounted) return;
    final saved = ref.read(faceMaskChoiceProvider.notifier).choose(on: on);
    final mask = _mask;
    if (mask != null && mask.blocked) {
      await _openCamera();
    } else {
      await mask?.setOn(on: on);
    }
    await saved;
  }

  /// Tries the mask again after it stopped, on a fresh camera if it never
  /// got onto this one.
  Future<void> _retryMask() async {
    final mask = _mask;
    if (mask == null) return;
    if (mask.blocked) {
      await _openCamera();
    } else {
      await mask.setOn(on: true);
    }
  }

  Future<void> _goLive() async {
    ref.read(liveCaptureProvider(widget.liveId).notifier).choose((
      front: _front,
      preset: presetFor(_quality),
    ));
    // The live opens its own camera: free this one first.
    final preview = _preview;
    _preview = null;
    await preview?.stop();
    setState(() => _starting = true);
    final result = await ref
        .read(liveRepositoryProvider)
        .startLive(widget.liveId);
    if (!mounted) return;
    setState(() => _starting = false);
    switch (result) {
      case Ok():
        context.pushReplacement(AppRoutes.sellerLiveFor(widget.liveId));
      case Err(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
        await _openCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(widget.liveId)).value;
    final items = live == null
        ? const <SellerItem>[]
        : ref.watch(sellerItemsProvider(live.sellerId)).value ??
              const <SellerItem>[];
    final products = productsCheck(live, items);
    final readiness = (
      camera: _camera,
      mic: _mic,
      network: networkCheck(_quality),
      products: products,
    );
    final ready = readyToGoLive(readiness);
    final onAir = live?.status == LiveStatus.live;
    final maskOn = ref.watch(faceMaskChoiceProvider).value ?? false;
    final mask = _mask;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Center(
            child: SizedBox(
              height: 220,
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _Preview(track: _preview),
                ),
              ),
            ),
          ),
          Center(
            child: TextButton.icon(
              key: const Key('checkSwitchCamera'),
              onPressed: () => unawaited(_switchCamera()),
              icon: const Icon(Icons.cameraswitch_outlined),
              label: Text(
                _front ? l10n.checkFrontCamera : l10n.checkBackCamera,
              ),
            ),
          ),
          if (ref.watch(faceMaskSupportedProvider).value ?? false)
            Center(
              child: TextButton.icon(
                key: const Key('checkFaceMask'),
                onPressed: () => unawaited(_toggleMask()),
                icon: const Icon(Icons.theater_comedy),
                label: Text(maskOn ? l10n.faceMaskOff : l10n.faceMaskOn),
              ),
            ),
          if (mask != null)
            Center(
              child: FaceMaskStatus(
                state: mask.state,
                reason: () => mask.failure,
                onRetry: _retryMask,
              ),
            ),
          if (_quality == LinkQuality.poor || _quality == LinkQuality.lost)
            Card(
              key: const Key('weakNetworkWarning'),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.network_check),
                title: Text(
                  _quality == LinkQuality.lost
                      ? l10n.checkNoNetwork
                      : l10n.checkWeakNetwork,
                ),
              ),
            ),
          _CheckTile(
            key: const Key('ready-camera'),
            state: _camera,
            title: l10n.checkCamera,
          ),
          _CheckTile(
            key: const Key('ready-mic'),
            state: _mic,
            title: l10n.checkMic,
          ),
          _CheckTile(
            key: const Key('ready-network'),
            state: readiness.network,
            title: l10n.checkNetwork,
            subtitle: _quality == LinkQuality.unknown
                ? null
                : l10n.checkQuality(presetLabel(presetFor(_quality))),
          ),
          _CheckTile(
            key: const Key('ready-products'),
            state: products,
            title: l10n.checkProducts,
            subtitle: products == CheckState.ok ? null : l10n.checkProductsHelp,
          ),
          Center(
            child: TextButton.icon(
              key: const Key('recheck'),
              onPressed: () => unawaited(_runChecks()),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.checkAgain),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('rehearsal'),
                  onPressed: () => unawaited(
                    context.push(AppRoutes.rehearsalFor(widget.liveId)),
                  ),
                  child: Text(l10n.rehearsalButton),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('checkGoLive'),
                  onPressed: onAir || !ready || _starting
                      ? null
                      : () => unawaited(_goLive()),
                  child: Text(l10n.goLiveButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Products are ready when the live has products and all can be pinned.
/// Otherwise a warning: the seller may still go live and add them on air.
CheckState productsCheck(LiveSession? live, List<SellerItem> items) {
  if (live == null) return CheckState.checking;
  final byId = {for (final i in items) i.id: i};
  final planned = [for (final id in live.productIds) ?byId[id]];
  if (planned.isEmpty || !planned.every(canPin)) return CheckState.warning;
  return CheckState.ok;
}

/// `720p`, `540p`, `360p`.
String presetLabel(StreamPreset preset) => switch (preset) {
  StreamPreset.p720 => '720p',
  StreamPreset.p540 => '540p',
  StreamPreset.p360 => '360p',
};

class _Preview extends StatelessWidget {
  const _Preview({required this.track});

  final LocalVideoTrack? track;

  @override
  Widget build(BuildContext context) {
    final t = track;
    if (t != null) return VideoTrackRenderer(t, fit: VideoViewFit.cover);
    return ColoredBox(
      key: const Key('checkPreviewPlaceholder'),
      color: Colors.black87,
      child: Center(
        child: Text(
          AppLocalizations.of(context).checkNoPreview,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({
    required this.state,
    required this.title,
    this.subtitle,
    super.key,
  });

  final CheckState state;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (icon, color, label) = switch (state) {
      CheckState.checking => (
        Icons.hourglass_empty,
        scheme.outline,
        l10n.checkChecking,
      ),
      CheckState.ok => (Icons.check_circle, scheme.primary, l10n.checkOk),
      CheckState.warning => (
        Icons.warning_amber,
        scheme.tertiary,
        l10n.checkWarning,
      ),
      CheckState.failed => (
        Icons.error_outline,
        scheme.error,
        l10n.checkFailed,
      ),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Text(label, style: TextStyle(color: color)),
    );
  }
}
