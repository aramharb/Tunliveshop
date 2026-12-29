import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/market_product_card.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

const double _gap = 4;

/// The next page is asked for this many pixels before the end.
const double feedLoadAhead = 600;

/// A product feed (Accueil, shop page): the grid of cards, or one [ticket]
/// per row when given, and what comes under it, or loading, empty and error
/// with a retry.
List<Widget> productFeedSlivers({
  required MarketState state,
  required VoidCallback onRetry,
  required String emptyText,
  Widget Function(FeedProduct product, int index)? ticket,
}) {
  final products = state.products;
  if (products.isEmpty) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: state.loading
                ? const CircularProgressIndicator()
                : state.failure != null
                ? _Failure(failure: state.failure!, onRetry: onRetry)
                : Text(
                    emptyText,
                    key: const Key('marketEmpty'),
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      ),
    ];
  }
  return [
    if (ticket != null)
      SliverList.builder(
        itemCount: products.length,
        itemBuilder: (context, i) => ticket(products[i], i),
      )
    else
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
              mainAxisExtent: MarketProductCard.heightFor(context, width),
            ),
            itemCount: products.length,
            itemBuilder: (context, i) =>
                MarketProductCard(product: products[i], width: width, index: i),
          );
        },
      ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: state.failure != null
              ? _Failure(failure: state.failure!, onRetry: onRetry)
              : state.loading && state.next != null
              ? const CircularProgressIndicator()
              : null,
        ),
      ),
    ),
  ];
}

/// Says that a pull to refresh failed while the old products stay on screen.
void showRefreshFailure(BuildContext context, MarketState after) {
  if (after.failure case final failure? when after.products.isNotEmpty) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failureText(AppLocalizations.of(context), failure)),
        ),
      );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(failureText(l10n, failure), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('marketRetry'),
          onPressed: onRetry,
          child: Text(l10n.retry),
        ),
      ],
    );
  }
}
