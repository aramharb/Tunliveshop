import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A list older than this is checked again when the person comes back to it.
const Duration staleAfter = Duration(minutes: 1);

/// Whether the person can see the app. Inactive still shows it (a
/// notification shade pulled down).
bool isAppVisible(AppLifecycleState? state) => switch (state) {
  null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
  AppLifecycleState.hidden ||
  AppLifecycleState.paused ||
  AppLifecycleState.detached => false,
};

/// Calls [onReturn] each time [child] is seen again after another tab, a page
/// on top or the background hid it. No timer: nothing runs while it is hidden.
class ReturnListener extends StatefulWidget {
  const ReturnListener({
    required this.onReturn,
    required this.child,
    super.key,
  });

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<ReturnListener> createState() => _ReturnListenerState();
}

class _ReturnListenerState extends State<ReturnListener>
    with WidgetsBindingObserver {
  late bool _appVisible = isAppVisible(WidgetsBinding.instance.lifecycleState);
  bool? _visible;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appVisible = isAppVisible(state);
    _update();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  void _update() {
    // Off behind another tab or page.
    final visible = _appVisible && TickerMode.valuesOf(context).enabled;
    if (visible && _visible == false) {
      // After the frame: a reload cannot start while widgets are built.
      scheduleMicrotask(() {
        if (mounted) widget.onReturn();
      });
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
