import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';

/// The photos of one product, one after the other (scope 14).
///
/// They change only while the square is on screen: nothing moves behind
/// another tab or page, in the background, or when the phone asks for less
/// motion. The next photo is loaded just before it is shown, so one that does
/// not load is skipped and the current one stays.
class RotatingProductPhoto extends StatefulWidget {
  const RotatingProductPhoto({
    required this.urls,
    required this.width,
    this.index = 0,
    super.key,
  });

  final List<String> urls;
  final double width;

  /// Place among other squares: neighbours change at different moments.
  final int index;

  /// How long a photo stays.
  static const Duration interval = Duration(seconds: 3);
  static const Duration fade = Duration(milliseconds: 500);

  /// The wait before the first change: around [interval], different for every
  /// [index] (golden ratio steps never fall on the same moment).
  @visibleForTesting
  static Duration firstWait(int index) =>
      interval * (0.5 + (index * 0.6180339887) % 1);

  @override
  State<RotatingProductPhoto> createState() => _RotatingProductPhotoState();
}

class _RotatingProductPhotoState extends State<RotatingProductPhoto>
    with WidgetsBindingObserver {
  Timer? _timer;
  int _shown = 0;

  /// Photos that did not load, skipped until the square starts again.
  final Set<int> _failed = {};

  /// Changes at every start and stop, so a photo still loading is ignored.
  int _run = 0;
  bool _running = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground = isAppVisible(WidgetsBinding.instance.lifecycleState);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = isAppVisible(state);
    _update();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(RotatingProductPhoto old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.urls, widget.urls)) {
      _stop();
      _shown = 0;
      _update();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _update() {
    // Android and iOS each have their own switch.
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context);
    if (still) _shown = 0;
    // Off behind another tab or page.
    final uncovered = TickerMode.valuesOf(context).enabled;
    final run = widget.urls.length > 1 && !still && uncovered && _foreground;
    if (run == _running) return;
    run ? _start() : _stop();
  }

  void _start() {
    _running = true;
    _run++;
    _failed.clear();
    _wait(RotatingProductPhoto.firstWait(widget.index));
  }

  void _stop() {
    _running = false;
    _run++;
    _timer?.cancel();
    _timer = null;
  }

  void _wait([Duration duration = RotatingProductPhoto.interval]) =>
      _timer = Timer(duration, () => unawaited(_showNext()));

  Future<void> _showNext() async {
    // Kept ready just outside the view: load and change nothing.
    if (!_onScreen()) return _wait();
    final next = _next();
    if (next == null) return;
    final image = ProductPhoto.imageFor(
      context,
      widget.urls[next],
      widget.width,
    );
    final run = _run;
    var loaded = image != null;
    if (image != null) {
      await precacheImage(image, context, onError: (_, _) => loaded = false);
    }
    if (!mounted || run != _run) return;
    if (!loaded) {
      _failed.add(next);
    } else if (_onScreen()) {
      setState(() => _shown = next);
    }
    _wait();
  }

  /// The photo after the one shown, or null when no other one loads.
  int? _next() {
    final count = widget.urls.length;
    for (var step = 1; step < count; step++) {
      final i = (_shown + step) % count;
      if (!_failed.contains(i)) return i;
    }
    return null;
  }

  bool _onScreen() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final view = RenderAbstractViewport.maybeOf(box);
    if (view is! RenderBox) return true;
    final viewport = view as RenderBox;
    final at = box.localToGlobal(Offset.zero, ancestor: viewport) & box.size;
    return at.overlaps(Offset.zero & viewport.size);
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    if (urls.length < 2) {
      return ProductPhoto(url: urls.firstOrNull, width: widget.width);
    }
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: RotatingProductPhoto.fade,
        // The old photo stays whole under the new one, so the fade never
        // shows the dark background.
        switchOutCurve: const Threshold(0),
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: ProductPhoto(
          key: ValueKey(_shown),
          url: urls[_shown],
          width: widget.width,
        ),
      ),
    );
  }
}
