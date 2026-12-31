import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/app_shell.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/features/admin/presentation/admin_user_screen.dart';
import 'package:souk_live/features/admin/presentation/admin_users_screen.dart';
import 'package:souk_live/features/auth/data/auth_repository.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/auth/presentation/login_screen.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/live/presentation/live_form_screen.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/live/presentation/seller_control_screen.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';
import 'package:souk_live/features/messages/presentation/inbox_screen.dart';
import 'package:souk_live/features/messages/presentation/thread_screen.dart';
import 'package:souk_live/features/notifications/presentation/notifications_screen.dart';
import 'package:souk_live/features/reviews/presentation/review_screen.dart';
import 'package:souk_live/features/profile/presentation/address_form_screen.dart';
import 'package:souk_live/features/profile/presentation/addresses_screen.dart';
import 'package:souk_live/features/profile/presentation/edit_profile_screen.dart';
import 'package:souk_live/features/profile/presentation/profile_screen.dart';
import 'package:souk_live/features/seller_application/presentation/seller_application_screen.dart';
import 'package:souk_live/features/seller_items/presentation/boutique_screen.dart';
import 'package:souk_live/features/seller_items/presentation/inventory_screen.dart';
import 'package:souk_live/features/seller_items/presentation/item_form_screen.dart';
import 'package:souk_live/features/seller_items/presentation/prepare_live_screen.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/app/web_sellers_only_screen.dart';
import 'package:souk_live/features/live/presentation/pre_live_check_screen.dart';
import 'package:souk_live/features/live/presentation/rehearsal_screen.dart';
import 'package:souk_live/features/shop/presentation/shop_edit_screen.dart';
import 'package:souk_live/features/shop/presentation/shop_screen.dart';
import 'package:souk_live/features/analytics/presentation/analytics_screen.dart';
import 'package:souk_live/features/analytics/presentation/live_summary_screen.dart';
import 'package:souk_live/features/coupons/presentation/coupons_screen.dart';
import 'package:souk_live/features/loyalty/presentation/loyalty_screen.dart';
import 'package:souk_live/features/trust/presentation/account_security_screen.dart';
import 'package:souk_live/features/loyalty/presentation/seller_loyalty_screen.dart';
import 'package:souk_live/features/finance/presentation/finance_screen.dart';
import 'package:souk_live/features/orders/presentation/cash_screen.dart';
import 'package:souk_live/features/orders/presentation/order_request_screens.dart';
import 'package:souk_live/features/orders/presentation/checkout_screen.dart';
import 'package:souk_live/features/studio/presentation/go_live_screen.dart';
import 'package:souk_live/features/following/presentation/saved_screen.dart';
import 'package:souk_live/features/discovery/presentation/lives_screen.dart';
import 'package:souk_live/features/discovery/presentation/market_screen.dart';
import 'package:souk_live/features/discovery/presentation/product_screen.dart';
import 'package:souk_live/features/orders/presentation/direct_checkout_screen.dart';
import 'package:souk_live/features/orders/presentation/my_orders_screen.dart';
import 'package:souk_live/features/orders/presentation/order_details_screen.dart';
import 'package:souk_live/features/orders/presentation/seller_orders_screen.dart';
import 'package:souk_live/features/studio/presentation/studio_screen.dart';
import 'package:souk_live/features/voice/presentation/voice_test_screen.dart';

part 'router.g.dart';

/// Route paths. Declare every route here and nowhere else.
abstract final class AppRoutes {
  static const String login = '/login';
  // Buyer tabs (scope 14): Accueil, Live, Lawwej, Commandes, Profil.
  static const String discovery = '/';
  static const String lives = '/lives';
  static const String discover = '/discover';

  // Seller tabs (Seller Hub): Hub, Stock, Go Live, Orders, Profile.
  static const String studio = '/studio';
  static const String studioShop = '/studio/shop';
  static const String finance = '/studio/finance';
  static const String analytics = '/studio/analytics';
  static const String coupons = '/studio/coupons';
  static const String sellerLoyalty = '/studio/loyalty';
  static const String inventory = '/stock';
  static const String goLive = '/golive';
  static const String sellerOrders = '/sales';
  static const String cash = '/sales/cash';
  static const String newItem = '/stock/new';
  static const String newLive = '/golive/new';
  static const String shop = '/shop/:sellerId';
  static const String product = '/product/:itemId';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String addresses = '/profile/addresses';
  static const String sellerApplication = '/profile/seller';
  static const String notifications = '/profile/notifications';
  static const String loyalty = '/profile/loyalty';
  static const String saved = '/profile/saved';
  static const String accountSecurity = '/profile/security';

  /// The mini boutique of a buyer who is not a seller (ADR 0022).
  static const String boutique = '/profile/boutique';
  static const String boutiqueNewItem = '/profile/boutique/new';
  static const String boutiqueOrders = '/profile/boutique/orders';

  /// Mock and dev builds only, for admins (scope 18.7).
  static const String admin = '/admin';
  static const String messages = '/messages';
  static const String thread = '/messages/:otherId';
  static const String newAddress = '/profile/addresses/new';
  static const String editAddress = '/profile/addresses/:addressId';
  static const String liveRoom = '/live/:liveId';
  static const String checkout = '/checkout/:orderId';

  /// Buying one product outside a live (ADR 0021).
  static const String directCheckout = '/buy/:itemId';
  static const String myOrders = '/orders';
  static const String order = '/orders/:orderId';
  static const String prepareLive = '/seller/prepare/:liveId';
  static const String sellerLive = '/seller/live/:liveId';
  static const String sellerControl = '/seller/control/:liveId';
  static const String liveCheck = '/seller/check/:liveId';
  static const String webSellersOnly = '/web-sellers';
  static const String rehearsal = '/seller/rehearsal/:liveId';
  static const String liveSummary = '/seller/summary/:liveId';

  /// Exists only in voice test builds ([voiceTestBuild], P4-10).
  static const String voiceTest = '/voice-test';

  static String liveRoomFor(String liveId) => '/live/$liveId';
  static String checkoutFor(String orderId) => '/checkout/$orderId';
  static String directCheckoutFor(String itemId) => '/buy/$itemId';
  static String directCheckoutAddressFor(String itemId) =>
      '/buy/$itemId/address';
  static String orderFor(String orderId) => '/orders/$orderId';
  static String reviewFor(String orderId) => '/orders/$orderId/review';
  static String newRequestFor(String orderId, {required bool report}) =>
      '/orders/$orderId/request?kind=${report ? 'report' : 'cancel'}';
  static String requestMessagesFor(String orderId, String requestId) =>
      '/orders/$orderId/request/$requestId';
  static String checkoutAddressFor(String orderId) =>
      '/checkout/$orderId/address';
  static String prepareLiveFor(String liveId) => '/seller/prepare/$liveId';
  static String sellerLiveFor(String liveId) => '/seller/live/$liveId';
  static String sellerControlFor(String liveId) => '/seller/control/$liveId';
  static String liveCheckFor(String liveId) => '/seller/check/$liveId';
  static String rehearsalFor(String liveId) => '/seller/rehearsal/$liveId';
  static String liveSummaryFor(String liveId) => '/seller/summary/$liveId';
  static String liveNewItemFor(String liveId) =>
      '/seller/live/$liveId/item/new';
  static String liveEditItemFor(String liveId, String itemId) =>
      '/seller/live/$liveId/item/$itemId';
  static String adminUserFor(String userId) => '/admin/$userId';
  static String shopFor(String sellerId) => '/shop/$sellerId';

  /// The shop form, opened by the seller from their own shop page.
  static String editShopFor(String sellerId) => '/shop/$sellerId/edit';
  static String productFor(String itemId) => '/product/$itemId';

  /// The conversation with [otherId]; [orderId] starts the next message about
  /// that order (P3-04), [itemId] about that product.
  static String threadWith(String otherId, {String? orderId, String? itemId}) =>
      Uri(
        path: '/messages/$otherId',
        queryParameters: orderId == null && itemId == null
            ? null
            : {'order': ?orderId, 'item': ?itemId},
      ).toString();
  static String editItemFor(String itemId) => '/stock/$itemId';
  static String boutiqueItemFor(String itemId) => '/profile/boutique/$itemId';
  static String editLiveFor(String liveId) => '/golive/$liveId';
  static String editAddressFor(String addressId) =>
      '/profile/addresses/$addressId';

  /// The buyer tabs of the bottom bar.
  static bool isBuyerTab(String location) =>
      location == discovery ||
      location == lives ||
      location == discover ||
      location == myOrders;

  /// Paths only sellers may open.
  static bool isSellerOnly(String location) => [
    studio,
    '/seller',
    inventory,
    goLive,
    sellerOrders,
  ].any(location.startsWith);
}

/// Tells the router to re-run its redirect whenever the user changes.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(AuthRepository auth) : user = auth.currentUser {
    _sub = auth.watchUser().listen((next) {
      if (next != user) {
        user = next;
        notifyListeners();
      }
    });
  }

  AppUser? user;
  late final StreamSubscription<AppUser?> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}

/// Redirect rules: signed out goes to login; buyers never reach seller pages.
/// On the web dashboard ([web], P4-08) buyers get a page that sends them to
/// the phone apps, and sellers open on the Hub instead of the buyer tabs.
/// The admin screen opens only for an admin, and only when the build has it
/// ([admin], scope 18.7).
String? authRedirect(
  AppUser? user,
  String location, {
  bool web = false,
  bool admin = false,
}) {
  final atLogin = location == AppRoutes.login;
  if (user == null) return atLogin ? null : AppRoutes.login;
  if (location.startsWith(AppRoutes.admin) && !(admin && user.isAdmin)) {
    return AppRoutes.discovery;
  }
  if (web) {
    if (!user.isSeller) {
      return location == AppRoutes.webSellersOnly
          ? null
          : AppRoutes.webSellersOnly;
    }
    if (atLogin ||
        location == AppRoutes.webSellersOnly ||
        location == AppRoutes.saved ||
        AppRoutes.isBuyerTab(location)) {
      return AppRoutes.studio;
    }
    return null;
  }
  if (atLogin || location == AppRoutes.webSellersOnly) {
    return AppRoutes.discovery;
  }
  if (!user.isSeller && AppRoutes.isSellerOnly(location)) {
    return AppRoutes.discovery;
  }
  // Approved as a seller: the same items and orders are in the studio.
  if (user.isSeller && location.startsWith(AppRoutes.boutique)) {
    return location == AppRoutes.boutiqueOrders
        ? AppRoutes.sellerOrders
        : AppRoutes.inventory;
  }
  return null;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = _AuthRefresh(ref.watch(authRepositoryProvider));
  final web = ref.watch(webDashboardProvider);
  final admin = ref.watch(appEnvProvider).adminEnabled;
  final router = GoRouter(
    initialLocation: AppRoutes.discovery,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      refresh.user,
      state.matchedLocation,
      web: web,
      admin: admin,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.webSellersOnly,
        builder: (context, state) => const WebSellersOnlyScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          // Branch indexes are used by AppShell: buyer 0 to 4, seller 5 to 8.
          _branch(AppRoutes.discovery, (_) => const MarketScreen()),
          _branch(AppRoutes.lives, (_) => const LivesScreen()),
          _branch(AppRoutes.discover, (_) => const DiscoveryScreen()),
          _branch(AppRoutes.myOrders, (_) => const MyOrdersScreen()),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  // Notifications and their switches (P2-10).
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) => const NotificationsScreen(),
                  ),
                  // Followed sellers' lives, saved lives, products and
                  // searches (P3-01).
                  GoRoute(
                    path: 'saved',
                    builder: (context, state) => const SavedScreen(),
                  ),
                  // Points, badges and reward codes (P3-09).
                  GoRoute(
                    path: 'loyalty',
                    builder: (context, state) => const LoyaltyScreen(),
                  ),
                  // Account safety: sign out other phones, report a hack.
                  GoRoute(
                    path: 'security',
                    builder: (context, state) => const AccountSecurityScreen(),
                  ),
                  // A buyer's own items for sale (ADR 0022).
                  GoRoute(
                    path: 'boutique',
                    builder: (context, state) => const BoutiqueScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const ItemFormScreen(),
                      ),
                      GoRoute(
                        path: 'orders',
                        builder: (context, state) =>
                            const SellerOrdersScreen(simple: true),
                      ),
                      GoRoute(
                        path: ':itemId',
                        builder: (context, state) => ItemFormScreen(
                          itemId: state.pathParameters['itemId'],
                        ),
                      ),
                    ],
                  ),
                  // Apply to sell (P2-08).
                  GoRoute(
                    path: 'seller',
                    builder: (context, state) =>
                        const SellerApplicationScreen(),
                  ),
                  GoRoute(
                    path: 'addresses',
                    builder: (context, state) => const AddressesScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const AddressFormScreen(),
                      ),
                      GoRoute(
                        path: ':addressId',
                        builder: (context, state) => AddressFormScreen(
                          addressId: state.pathParameters['addressId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.studio,
                builder: (context, state) => const StudioScreen(),
                routes: [
                  GoRoute(
                    path: 'shop',
                    builder: (context, state) => const ShopEditScreen(),
                  ),
                  // Money dashboard (scope 2.17).
                  GoRoute(
                    path: 'finance',
                    builder: (context, state) => const FinanceScreen(),
                  ),
                  // Basic analytics (scope 2.18).
                  GoRoute(
                    path: 'analytics',
                    builder: (context, state) => const AnalyticsScreen(),
                  ),
                  // Discount codes (P3-07).
                  GoRoute(
                    path: 'coupons',
                    builder: (context, state) => const CouponsScreen(),
                  ),
                  // Loyalty program and returning buyers (P3-09).
                  GoRoute(
                    path: 'loyalty',
                    builder: (context, state) => const SellerLoyaltyScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                builder: (context, state) => const InventoryScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const ItemFormScreen(),
                  ),
                  GoRoute(
                    path: ':itemId',
                    builder: (context, state) =>
                        ItemFormScreen(itemId: state.pathParameters['itemId']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.goLive,
                builder: (context, state) => const GoLiveScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const LiveFormScreen(),
                  ),
                  GoRoute(
                    path: ':liveId',
                    builder: (context, state) =>
                        LiveFormScreen(liveId: state.pathParameters['liveId']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sellerOrders,
                builder: (context, state) => const SellerOrdersScreen(),
                routes: [
                  // Cash check (scope 2.16).
                  GoRoute(
                    path: 'cash',
                    builder: (context, state) => const CashScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Recognition test of the voice commands (P4-10).
      if (voiceTestBuild)
        GoRoute(
          path: AppRoutes.voiceTest,
          builder: (context, state) => const VoiceTestScreen(),
        ),
      // Private messages (P3-04).
      GoRoute(
        path: AppRoutes.messages,
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: AppRoutes.thread,
        builder: (context, state) => ThreadScreen(
          otherId: state.pathParameters['otherId']!,
          orderId: state.uri.queryParameters['order'],
          itemId: state.uri.queryParameters['item'],
        ),
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (context, state) =>
            ShopScreen(sellerId: state.pathParameters['sellerId']!),
        routes: [
          GoRoute(
            path: 'edit',
            // The form is always about the signed-in seller.
            redirect: (context, state) {
              final sellerId = state.pathParameters['sellerId']!;
              final user = refresh.user;
              return user?.id == sellerId && user!.isSeller
                  ? null
                  : AppRoutes.shopFor(sellerId);
            },
            builder: (context, state) => const ShopEditScreen(),
          ),
        ],
      ),
      if (admin)
        GoRoute(
          path: AppRoutes.admin,
          builder: (context, state) => const AdminUsersScreen(),
          routes: [
            GoRoute(
              path: ':userId',
              builder: (context, state) =>
                  AdminUserScreen(userId: state.pathParameters['userId']!),
            ),
          ],
        ),
      // One product (scope 14).
      GoRoute(
        path: AppRoutes.product,
        builder: (context, state) =>
            ProductScreen(itemId: state.pathParameters['itemId']!),
      ),
      GoRoute(
        path: AppRoutes.order,
        builder: (context, state) =>
            OrderDetailsScreen(orderId: state.pathParameters['orderId']!),
        routes: [
          // The buyer's review (P3-05).
          GoRoute(
            path: 'review',
            builder: (context, state) =>
                ReviewScreen(orderId: state.pathParameters['orderId']!),
          ),
          // Buyer requests (P2-06).
          GoRoute(
            path: 'request',
            builder: (context, state) => RequestFormScreen(
              orderId: state.pathParameters['orderId']!,
              report: state.uri.queryParameters['kind'] == 'report',
            ),
          ),
          GoRoute(
            path: 'request/:requestId',
            builder: (context, state) => RequestMessagesScreen(
              orderId: state.pathParameters['orderId']!,
              requestId: state.pathParameters['requestId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) =>
            CheckoutScreen(orderId: state.pathParameters['orderId']!),
        routes: [
          GoRoute(
            path: 'address',
            builder: (context, state) => const AddressFormScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.directCheckout,
        builder: (context, state) =>
            DirectCheckoutScreen(itemId: state.pathParameters['itemId']!),
        routes: [
          GoRoute(
            path: 'address',
            builder: (context, state) => const AddressFormScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.liveRoom,
        builder: (context, state) =>
            LiveRoomScreen(liveId: state.pathParameters['liveId']!),
      ),
      // Post-live summary (scope 2.14).
      GoRoute(
        path: AppRoutes.liveSummary,
        builder: (context, state) =>
            LiveSummaryScreen(liveId: state.pathParameters['liveId']!),
      ),
      GoRoute(
        path: AppRoutes.prepareLive,
        builder: (context, state) =>
            PrepareLiveScreen(liveId: state.pathParameters['liveId']!),
      ),
      // Camera, microphone and network test before a live (P4-06).
      GoRoute(
        path: AppRoutes.liveCheck,
        builder: (context, state) =>
            PreLiveCheckScreen(liveId: state.pathParameters['liveId']!),
      ),
      // A private rehearsal with test buyers (P4-06).
      GoRoute(
        path: AppRoutes.rehearsal,
        builder: (context, state) =>
            RehearsalScreen(liveId: state.pathParameters['liveId']!),
      ),
      // The seller's second phone: controls without the camera (P4-04).
      GoRoute(
        path: AppRoutes.sellerControl,
        builder: (context, state) =>
            SellerControlScreen(liveId: state.pathParameters['liveId']!),
      ),
      GoRoute(
        path: AppRoutes.sellerLive,
        builder: (context, state) =>
            SellerLiveScreen(liveId: state.pathParameters['liveId']!),
        routes: [
          // Add or edit a product without leaving the live (scope 2.7).
          GoRoute(
            path: 'item/new',
            builder: (context, state) => const ItemFormScreen(),
          ),
          GoRoute(
            path: 'item/:itemId',
            builder: (context, state) =>
                ItemFormScreen(itemId: state.pathParameters['itemId']),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

StatefulShellBranch _branch(String path, Widget Function(GoRouterState) page) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => page(state))],
    );
