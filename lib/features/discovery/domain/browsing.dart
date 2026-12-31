import 'dart:math' as math;

import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';

/// What a buyer did that says what they like (owner, 29 Dec 2026, scope 3.2
/// and 4.4): a search, or a product, live or shop they opened.
enum BrowseKind { search, product, live, shop }

/// Only this much history counts; older steps are deleted.
const Duration browseWindow = Duration(days: 90);

/// A step counts half as much after this many days.
const double browseHalfLifeDays = 14;

/// At most this many steps are kept per buyer, newest first.
const int browseKeep = 300;

/// The same step again within this time is not written twice (a swipe back
/// and forth in the Live tab, a page opened again).
const Duration browseRepeatGap = Duration(seconds: 30);

/// A product opened this recently is left out of "Lik inti", so the row
/// brings new things rather than the page the buyer just left.
const Duration browseJustSeen = Duration(days: 1);

/// At most this many products of one seller in "Lik inti".
const int forYouPerSeller = 3;

/// The places "Lik inti" keeps after the sellers' products for the items of
/// buyers (ADR 0022).
const int forYouBuyerPlaces = 5;

/// The categories of the buyer's history that count for the lives.
const int forYouLiveCategories = 5;

/// One step of a buyer's history. The server fills [sellerId], [category],
/// [tags], [size] and [priceMillimes] from the product, live or shop itself;
/// a search keeps its words and the categories and tags they name.
class BrowseEvent {
  const BrowseEvent({
    required this.userId,
    required this.kind,
    required this.at,
    this.query,
    this.itemId,
    this.liveId,
    this.sellerId,
    this.category,
    this.tags = const [],
    this.size,
    this.priceMillimes,
  });

  final String userId;
  final BrowseKind kind;
  final DateTime at;

  /// The search's words, normalised; null for the other kinds.
  final String? query;
  final String? itemId;
  final String? liveId;
  final String? sellerId;
  final String? category;
  final List<String> tags;
  final String? size;
  final int? priceMillimes;

  /// Whether [other] is the same step (same kind and target).
  bool sameAs(BrowseEvent other) =>
      userId == other.userId &&
      kind == other.kind &&
      itemId == other.itemId &&
      liveId == other.liveId &&
      sellerId == other.sellerId &&
      query == other.query &&
      category == other.category;
}

/// How much one kind of signal counts before it ages.
double signalWeight(SignalKind kind) => switch (kind) {
  SignalKind.search => 1.2,
  SignalKind.product => 1,
  SignalKind.live => 0.8,
  SignalKind.shop => 0.6,
  SignalKind.bookmark => 1.2,
  SignalKind.purchase => 1.5,
};

/// Everything that says what a buyer likes: their history, plus what they
/// bookmarked and bought.
enum SignalKind { search, product, live, shop, bookmark, purchase }

SignalKind signalKindOf(BrowseKind kind) => switch (kind) {
  BrowseKind.search => SignalKind.search,
  BrowseKind.product => SignalKind.product,
  BrowseKind.live => SignalKind.live,
  BrowseKind.shop => SignalKind.shop,
};

typedef Signal = ({
  SignalKind kind,
  DateTime at,
  String? category,
  List<String> tags,
  String? size,
  String? sellerId,
  int? priceMillimes,
  String? query,
});

/// A buyer's history as a signal.
Signal signalOf(BrowseEvent e) => (
  kind: signalKindOf(e.kind),
  at: e.at,
  category: e.category,
  tags: e.tags,
  size: e.size,
  sellerId: e.sellerId,
  priceMillimes: e.priceMillimes,
  query: e.query,
);

/// What a buyer likes, each part weighted by how often and how lately it
/// came up. Same sums as `for_you_products` in SQL.
class InterestProfile {
  const InterestProfile({
    this.categories = const {},
    this.groups = const {},
    this.tags = const {},
    this.sizes = const {},
    this.sellers = const {},
    this.words = const {},
    this.averagePrice,
  });

  final Map<String, double> categories;
  final Map<String, double> groups;
  final Map<String, double> tags;
  final Map<String, double> sizes;
  final Map<String, double> sellers;

  /// Searched words, normalised as in [queryWords].
  final Map<String, double> words;

  /// Weighted average price of the products seen, bookmarked or bought.
  final double? averagePrice;

  bool get isEmpty =>
      categories.isEmpty &&
      tags.isEmpty &&
      sellers.isEmpty &&
      words.isEmpty &&
      sizes.isEmpty;

  /// The strongest categories, for the lives (P3-03).
  List<String> topCategories([int n = forYouLiveCategories]) {
    final sorted = categories.entries.toList()
      ..sort((a, b) {
        final byWeight = b.value.compareTo(a.value);
        return byWeight != 0 ? byWeight : a.key.compareTo(b.key);
      });
    return [for (final e in sorted.take(n)) e.key];
  }
}

/// The weight of a signal of [kind] made at [at], seen at [now].
double decayedWeight(SignalKind kind, DateTime at, DateTime now) {
  final days = now.difference(at).inSeconds / Duration.secondsPerDay;
  return signalWeight(kind) *
      math.pow(0.5, math.max(0, days) / browseHalfLifeDays);
}

/// Builds a profile from [signals]; those older than [browseWindow] count
/// for nothing.
InterestProfile interestProfile({
  required DateTime now,
  required Iterable<Signal> signals,
}) {
  final since = now.subtract(browseWindow);
  final categories = <String, double>{};
  final groups = <String, double>{};
  final tags = <String, double>{};
  final sizes = <String, double>{};
  final sellers = <String, double>{};
  final words = <String, double>{};
  var priceSum = 0.0;
  var priceWeight = 0.0;
  void add(Map<String, double> m, String key, double w) =>
      m[key] = (m[key] ?? 0) + w;
  for (final s in signals) {
    if (!s.at.isAfter(since)) continue;
    final w = decayedWeight(s.kind, s.at, now);
    if (s.category case final c?) {
      add(categories, c, w);
      add(groups, groupOf(c), w);
    }
    for (final t in s.tags.toSet()) {
      add(tags, t, w);
    }
    if (s.size case final size?) add(sizes, size, w);
    if (s.sellerId case final id?) add(sellers, id, w);
    if (s.query case final q?) {
      for (final word in queryWords(q).toSet()) {
        add(words, word, w);
      }
    }
    if (s.priceMillimes case final p?) {
      priceSum += p * w;
      priceWeight += w;
    }
  }
  return InterestProfile(
    categories: categories,
    groups: groups,
    tags: tags,
    sizes: sizes,
    sellers: sellers,
    words: words,
    averagePrice: priceWeight == 0 ? null : priceSum / priceWeight,
  );
}

/// A product that could be shown in "Lik inti".
typedef ForYouCandidate = ({
  String id,
  String sellerId,
  String category,
  List<String> tags,
  String? size,
  int priceMillimes,
  DateTime createdAt,

  /// Title, description and category, normalised (`search_text` in SQL).
  String searchText,
});

/// `search_text` of a product, as the server builds it.
String productSearchText(String title, String? description, String category) =>
    normalizeArabizi('$title ${description ?? ''} $category');

/// How well a product fits the buyer, 0 to about 115, one decimal. Same
/// weights as `for_you_products` in SQL: its category 25, its category group
/// 15, its best tag 15, its size 10, its seller 15, a searched word in it 10
/// (each as a share of the strongest one), a price near what the buyer looks
/// at 5, a followed seller 5, new this week 5, and the seller's score x 0.1.
double forYouScore({
  required ForYouCandidate p,
  required InterestProfile profile,
  required DateTime now,
  required bool followed,
  required double sellerScore,
}) {
  double share(Map<String, double> m, String? key) {
    if (key == null || m.isEmpty) return 0;
    final top = m.values.reduce(math.max);
    return top <= 0 ? 0 : (m[key] ?? 0) / top;
  }

  double best(Map<String, double> m, Iterable<String> keys) =>
      keys.fold(0, (b, k) => math.max(b, share(m, k)));

  final words = profile.words.keys.where(p.searchText.contains);
  final avg = profile.averagePrice;
  final score =
      25 * share(profile.categories, p.category) +
      15 * share(profile.groups, groupOf(p.category)) +
      15 * best(profile.tags, p.tags) +
      10 * share(profile.sizes, p.size) +
      15 * share(profile.sellers, p.sellerId) +
      10 * best(profile.words, words) +
      (avg != null &&
              p.priceMillimes >= avg * 0.5 &&
              p.priceMillimes <= avg * 1.6
          ? 5
          : 0) +
      (followed ? 5 : 0) +
      (now.difference(p.createdAt) < const Duration(days: 7) ? 5 : 0) +
      sellerScore * 0.1;
  return (score * 10).round() / 10;
}

/// "Lik inti": the products on sale that fit the buyer best, at most
/// [forYouPerSeller] per seller, best first, then newest. A new buyer with
/// no history gets the newest products of the best-rated sellers.
/// [candidates] are already on sale, not the buyer's own and not bought;
/// those in [justSeen] (opened within [browseJustSeen]) are left out.
List<ForYouCandidate> recommendProducts({
  required DateTime now,
  required Iterable<ForYouCandidate> candidates,
  required InterestProfile profile,
  required Set<String> followed,
  required Set<String> justSeen,
  required double Function(String sellerId) sellerScore,
  int limit = 20,
}) {
  final scored =
      [
        for (final p in candidates)
          if (!justSeen.contains(p.id))
            (
              p,
              forYouScore(
                p: p,
                profile: profile,
                now: now,
                followed: followed.contains(p.sellerId),
                sellerScore: sellerScore(p.sellerId),
              ),
            ),
      ]..sort((a, b) {
        final byScore = b.$2.compareTo(a.$2);
        if (byScore != 0) return byScore;
        final byDate = b.$1.createdAt.compareTo(a.$1.createdAt);
        return byDate != 0 ? byDate : b.$1.id.compareTo(a.$1.id);
      });
  final perSeller = <String, int>{};
  final out = <ForYouCandidate>[];
  final max = limit.clamp(1, 50);
  for (final (p, _) in scored) {
    final n = perSeller[p.sellerId] ?? 0;
    if (n >= forYouPerSeller) continue;
    perSeller[p.sellerId] = n + 1;
    out.add(p);
    if (out.length == max) break;
  }
  return out;
}

/// The items of buyers in "Lik inti", shown after the sellers' products (ADR
/// 0022): only of a category group in [profile], the owner with the most
/// [points] first, then the newest; at most [forYouPerSeller] per person and
/// [forYouBuyerPlaces] in all. [candidates] are as in [recommendProducts].
List<ForYouCandidate> recommendBuyerItems({
  required Iterable<ForYouCandidate> candidates,
  required InterestProfile profile,
  required Set<String> justSeen,
  required int Function(String userId) points,
}) {
  final sorted =
      [
        for (final p in candidates)
          if (!justSeen.contains(p.id) &&
              profile.groups.containsKey(groupOf(p.category)))
            p,
      ]..sort((a, b) {
        final byPoints = points(b.sellerId).compareTo(points(a.sellerId));
        if (byPoints != 0) return byPoints;
        final byDate = b.createdAt.compareTo(a.createdAt);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
  final perPerson = <String, int>{};
  return [
    for (final p in sorted)
      if ((perPerson[p.sellerId] = (perPerson[p.sellerId] ?? 0) + 1) <=
          forYouPerSeller)
        p,
  ].take(forYouBuyerPlaces).toList();
}
