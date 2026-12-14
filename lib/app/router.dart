import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/seller_items/presentation/prepare_live_screen.dart';

part 'router.g.dart';

/// Route paths. Declare every route here and nowhere else.
abstract final class AppRoutes {
  static const String discovery = '/';
  static const String liveRoom = '/live/:liveId';
  static const String prepareLive = '/seller/prepare';

  static String liveRoomFor(String liveId) => '/live/$liveId';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.discovery,
    routes: [
      GoRoute(
        path: AppRoutes.discovery,
        builder: (context, state) => const DiscoveryScreen(),
      ),
      GoRoute(
        path: AppRoutes.liveRoom,
        builder: (context, state) =>
            LiveRoomScreen(liveId: state.pathParameters['liveId']!),
      ),
      GoRoute(
        path: AppRoutes.prepareLive,
        builder: (context, state) => const PrepareLiveScreen(),
      ),
    ],
  );
}
