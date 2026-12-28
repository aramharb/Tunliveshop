import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/shopping_mode.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/presentation/market_product_card.dart';
import 'package:souk_live/features/discovery/presentation/market_sheets.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/messages/presentation/message_providers.dart';
import 'package:souk_live/features/notifications/presentation/notification_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The buyer's Accueil (scope 14): products for sale, two photos per row.
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ReturnListener(
      onReturn: () => unawaited(
        ref.read(marketViewModelProvider.notifier).refreshIfStale(),
      ),
      child: const SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(),
            _Tabs(),
            SizedBox(height: 4),
            Expanded(child: _Feed()),
          ],
        ),
      ),
    ),
  );
}

/// Menu, app name, messages, search and "...".
class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final messages = ref.watch(unreadConversationCountProvider);
    final notifications = ref.watch(unreadNotificationCountProvider);
    return Row(
      children: [
        IconButton(
          key: const Key('marketMenu'),
          tooltip: l10n.marketMenu,
          iconSize: 28,
          icon: const Icon(Icons.menu),
          onPressed: () => unawaited(showMarketMenu(context)),
        ),
        Expanded(
          child: Text(
            l10n.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          key: const Key('marketMessages'),
          tooltip: l10n.messagesTitle,
          iconSize: 28,
          icon: Badge(
            isLabelVisible: messages > 0,
            label: Text('$messages'),
            child: const Icon(Icons.chat_bubble),
          ),
          onPressed: () => unawaited(context.push(AppRoutes.messages)),
        ),
        IconButton(
          key: const Key('marketSearch'),
          tooltip: l10n.navDiscover,
          iconSize: 28,
          icon: const Icon(Icons.search),
          onPressed: () => context.go(AppRoutes.discover),
        ),
        PopupMenuButton<String>(
          key: const Key('marketOptions'),
          tooltip: l10n.marketOptions,
          iconSize: 28,
          icon: Badge(
            isLabelVisible: notifications > 0,
            smallSize: 8,
            child: const Icon(Icons.pending_outlined),
          ),
          onSelected: (path) => unawaited(context.push(path)),
          itemBuilder: (context) => [
            PopupMenuItem(
              key: const Key('optionNotifications'),
              value: AppRoutes.notifications,
              child: Text(
                notifications > 0
                    ? '${l10n.notificationsTile} ($notifications)'
                    : l10n.notificationsTile,
              ),
            ),
            PopupMenuItem(
              key: const Key('optionSaved'),
              value: AppRoutes.saved,
              child: Text(l10n.profileSaved),
            ),
          ],
        ),
      ],
    );
  }
}

/// Vendre, Découvrir, Locale, Plus, then the location pin.
class _Tabs extends ConsumerWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(marketViewModelProvider.select((s) => s.filter));
    // Kept alive here so a tap on Locale already knows the answer.
    final home = ref.watch(buyerGovernorateProvider);
    final feed = ref.read(marketViewModelProvider.notifier);
    final governorate = filter.governorate;
    final category = filter.category;
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                _Tab(
                  key: const Key('marketSell'),
                  label: l10n.marketSell,
                  onTap: () => _sell(context, ref),
                ),
                _Tab(
                  key: const Key('marketDiscover'),
                  label: l10n.marketDiscover,
                  selected: governorate == null,
                  onTap: feed.showAll,
                ),
                _Tab(
                  key: const Key('marketLocal'),
                  label: governorate == null
                      ? l10n.marketLocal
                      : '${l10n.marketLocal} · ${governorate.label}',
                  selected: governorate != null,
                  onTap: () => home == null
                      ? unawaited(pickMarketGovernorate(context, ref))
                      : feed.showGovernorate(home),
                ),
                _Tab(
                  key: const Key('marketMore'),
                  label: category == null
                      ? l10n.marketMore
                      : categoryLabel(l10n, category),
                  arrow: true,
                  selected: category != null,
                  onTap: () => unawaited(pickMarketCategory(context)),
                ),
              ],
            ),
          ),
        ),
        Container(width: 1, height: 24, color: AppTheme.surface3),
        IconButton(
          key: const Key('marketPin'),
          tooltip: l10n.marketPickGovernorate,
          icon: const Icon(Icons.location_on),
          onPressed: () => unawaited(pickMarketGovernorate(context, ref)),
        ),
      ],
    );
  }

  /// A seller goes back to selling; a buyer sees how to become one.
  void _sell(BuildContext context, WidgetRef ref) {
    if (ref.read(currentUserProvider).value?.isSeller ?? false) {
      ref.read(shoppingModeProvider.notifier).set(shopping: false);
      context.go(AppRoutes.studio);
    } else {
      unawaited(context.push(AppRoutes.sellerApplication));
    }
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.arrow = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: selected ? Colors.white : Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (arrow)
                    Icon(Icons.keyboard_arrow_down, size: 18, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feed extends ConsumerWidget {
  const _Feed();

  static const double _gap = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(marketViewModelProvider);
    final feed = ref.read(marketViewModelProvider.notifier);
    final products = state.products;
    return RefreshIndicator(
      onRefresh: () async {
        await feed.refresh();
        if (!context.mounted) return;
        final after = ref.read(marketViewModelProvider);
        if (after.failure case final failure? when after.products.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
        }
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 600) unawaited(feed.loadMore());
          return false;
        },
        child: CustomScrollView(
          // Another filter starts again from the top.
          key: ValueKey(state.filter),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: products.isEmpty
              ? [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: state.loading
                          ? const CircularProgressIndicator()
                          : state.failure != null
                          ? _Failure(failure: state.failure!)
                          : Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(
                                l10n.marketEmpty,
                                key: const Key('marketEmpty'),
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  ),
                ]
              : [
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final all = constraints.crossAxisExtent;
                      // Two per row on a phone, more on a tablet.
                      final columns = max(2, all ~/ 300);
                      final width = (all - _gap * (columns - 1)) / columns;
                      return SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: _gap,
                          mainAxisExtent: MarketProductCard.heightFor(
                            context,
                            width,
                          ),
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, i) => MarketProductCard(
                          product: products[i],
                          width: width,
                          index: i,
                        ),
                      );
                    },
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: state.failure != null
                            ? _Failure(failure: state.failure!)
                            : state.loading && state.next != null
                            ? const CircularProgressIndicator()
                            : null,
                      ),
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}

class _Failure extends ConsumerWidget {
  const _Failure({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(failureText(l10n, failure), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('marketRetry'),
          onPressed: () =>
              unawaited(ref.read(marketViewModelProvider.notifier).retry()),
          child: Text(l10n.retry),
        ),
      ],
    );
  }
}
