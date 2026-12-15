import 'package:souk_live/features/live/domain/broadcast.dart';

/// One line of the pre-live check (scope 2.5).
enum CheckState { checking, ok, warning, failed }

/// What a network test measured: whether the phone is online and how long a
/// small request to the app's own server took. [roundTrip] is null when the
/// request failed.
typedef NetworkProbe = ({bool online, Duration? roundTrip});

/// A round trip under this is excellent for a live.
const Duration excellentRoundTrip = Duration(milliseconds: 300);

/// Over this the live will stutter: the seller is warned.
const Duration poorRoundTrip = Duration(milliseconds: 800);

/// The link quality a probe shows.
LinkQuality qualityFromProbe(NetworkProbe probe) {
  final rtt = probe.roundTrip;
  if (!probe.online || rtt == null) return LinkQuality.lost;
  if (rtt < excellentRoundTrip) return LinkQuality.excellent;
  if (rtt < poorRoundTrip) return LinkQuality.good;
  return LinkQuality.poor;
}

/// The check line for a link quality: a poor link warns, a lost one fails.
CheckState networkCheck(LinkQuality quality) => switch (quality) {
  LinkQuality.unknown => CheckState.checking,
  LinkQuality.lost => CheckState.failed,
  LinkQuality.poor => CheckState.warning,
  LinkQuality.good || LinkQuality.excellent => CheckState.ok,
};

/// The highest video the seller's phone sends for a link quality. LiveKit
/// also lowers it on its own during the live (simulcast and dynacast), so
/// this is the starting point, not a cap (scope 2.5).
enum StreamPreset { p720, p540, p360 }

StreamPreset presetFor(LinkQuality quality) => switch (quality) {
  LinkQuality.excellent || LinkQuality.unknown => StreamPreset.p720,
  LinkQuality.good => StreamPreset.p540,
  LinkQuality.poor || LinkQuality.lost => StreamPreset.p360,
};

/// The four readiness lines shown before going live.
typedef Readiness = ({
  CheckState camera,
  CheckState mic,
  CheckState network,
  CheckState products,
});

/// The live can start when nothing failed and nothing is still checking. A
/// warning (weak network) lets the seller start anyway, after the warning.
bool readyToGoLive(Readiness r) => [
  r.camera,
  r.mic,
  r.network,
  r.products,
].every((s) => s == CheckState.ok || s == CheckState.warning);

/// What the pre-live check chose for the live: the camera and the starting
/// video quality. Without a check the live starts on the front camera in
/// 720p.
typedef CaptureChoice = ({bool front, StreamPreset preset});

const CaptureChoice defaultCapture = (front: true, preset: StreamPreset.p720);
