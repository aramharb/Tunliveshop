import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/shopping_mode.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Shell branch indexes (see the router).
abstract final class Tabs {
  static const int home = 0;
  static const int lives = 1;
  static const int discover = 2;
  static const int orders = 3;
  static const int profile = 4;
  static const int hub = 5;
  static const int stock = 6;
  static const int goLive = 7;
  static const int sales = 8;

  static const List<int> buyer = [home, lives, discover, orders, profile];
  static const List<int> seller = [hub, stock, goLive, sales, profile];
}

/// Bottom navigation per scope section 14. Buyers: Accueil, Live, Lawwej,
/// Commandes, Profil. Sellers: Hub, Stock, Go Live, Orders, Profile, and they
/// can switch to the buyer bar to shop.
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isSeller =
        ref.watch(currentUserProvider.select((u) => u.value?.isSeller)) ??
        false;
    // The web dashboard is for selling only (P4-08).
    final shopping =
        ref.watch(shoppingModeProvider) && !ref.watch(webDashboardProvider);
    final index = shell.currentIndex;
    final sellerBar = isSeller && !shopping;
    final tabs = sellerBar ? Tabs.seller : Tabs.buyer;
    if (sellerBar && !tabs.contains(index)) {
      // A seller in Hub mode on a buyer tab (the app opens on Home): go to
      // the Hub.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => shell.goBranch(Tabs.hub),
      );
    }
    final selected = tabs.indexOf(index);
    final unseen = ref.watch(
      sellerBar ? unseenSellerOrdersProvider : unseenBuyerOrdersProvider,
    );
    final ordersDest = NavigationDestination(
      key: const Key('navOrders'),
      icon: Badge(
        isLabelVisible: unseen > 0,
        label: Text('$unseen', key: const Key('ordersBadge')),
        child: Semantics(
          label: unseen > 0 ? l10n.ordersUnseen(unseen) : null,
          child: const Icon(Icons.receipt_long_outlined),
        ),
      ),
      selectedIcon: Badge(
        isLabelVisible: unseen > 0,
        label: Text('$unseen'),
        child: const Icon(Icons.receipt_long),
      ),
      label: l10n.navOrders,
    );
    final destinations = sellerBar
        ? [
            _dest(Icons.dashboard_outlined, Icons.dashboard, l10n.navHub),
            _dest(Icons.inventory_2_outlined, Icons.inventory_2, l10n.navStock),
            NavigationDestination(
              icon: const _CreateIcon(),
              selectedIcon: const _CreateIcon(),
              label: l10n.navGoLive,
            ),
            ordersDest,
            _dest(Icons.person_outline, Icons.person, l10n.navProfile),
          ]
        : [
            _dest(Icons.home_outlined, Icons.home, l10n.navHome),
            _dest(
              Icons.live_tv_outlined,
              Icons.live_tv,
              l10n.navLive,
              key: const Key('navLive'),
            ),
            _dest(Icons.search_outlined, Icons.search, l10n.navDiscover),
            ordersDest,
            _dest(Icons.person_outline, Icons.person, l10n.navProfile),
          ];
    void go(int i) =>
        shell.goBranch(tabs[i], initialLocation: tabs[i] == shell.currentIndex);
    final current = selected < 0 ? 0 : selected;
    final barKey = Key(sellerBar ? 'sellerBar' : 'buyerBar');
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide screens (the web dashboard, tablets): a side rail (P4-08).
        if (constraints.maxWidth >= railBreakpoint) {
          final extended = constraints.maxWidth >= extendedRailBreakpoint;
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  key: barKey,
                  extended: extended,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  selectedIndex: current,
                  onDestinationSelected: go,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: KeyedSubtree(key: d.key, child: d.icon),
                        selectedIcon: d.selectedIcon,
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: shell),
              ],
            ),
          );
        }
        return Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            key: barKey,
            selectedIndex: current,
            onDestinationSelected: go,
            destinations: destinations,
          ),
        );
      },
    );
  }

  static NavigationDestination _dest(
    IconData icon,
    IconData selected,
    String label, {
    Key? key,
  }) => NavigationDestination(
    key: key,
    icon: Icon(icon),
    selectedIcon: Icon(selected),
    label: label,
  );
}

/// The middle "+" of the seller bar (Go Live), white like a short-video app.
class _CreateIcon extends StatelessWidget {
  const _CreateIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 28,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
    ),
    child: const Icon(Icons.add, color: Colors.black, size: 22),
  );
}
