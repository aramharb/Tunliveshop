import 'package:freezed_annotation/freezed_annotation.dart';

part 'broadcast.freezed.dart';

/// How good the seller's own connection is (LiveKit connection quality).
enum LinkQuality { unknown, lost, poor, good, excellent }

/// What the seller turned on or off during the live (scope 2.6).
@freezed
abstract class BroadcastControls with _$BroadcastControls {
  const factory BroadcastControls({
    @Default(true) bool micOn,
    @Default(true) bool cameraOn,
    @Default(true) bool frontCamera,
    @Default(false) bool faceMaskOn,
  }) = _BroadcastControls;
}

/// Time on air as `mm:ss`, or `h:mm:ss` after an hour. Negative is `00:00`.
String formatElapsed(Duration elapsed) {
  final seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
