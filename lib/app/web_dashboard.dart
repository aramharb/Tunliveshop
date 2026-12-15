import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'web_dashboard.g.dart';

/// True in the browser: the app is then the seller's web dashboard
/// (scope 1, P4-08). Buyers use the phone apps; a web buyer app is out of
/// scope (18.3). Tests override it.
@Riverpod(keepAlive: true)
bool webDashboard(Ref ref) => kIsWeb;

/// Pages wider than this are centered in the browser window.
const double webMaxWidth = 1280;

/// From this width the navigation moves to a side rail.
const double railBreakpoint = 840;

/// From this width the side rail shows its labels.
const double extendedRailBreakpoint = 1200;
