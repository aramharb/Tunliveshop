import 'package:souk_live/core/catalog/categories.dart';

/// A product or a live keeps at most this many tags (scope 2.4, 18.6).
const int maxTags = 10;

/// The ready-made tags a seller ticks (scope 18.6), in groups. Older lives
/// may still have typed tags that are not here; they are kept as they are.
enum TagGroup {
  forWhom(
    ['nsa', 'rjel', 'sghar', 'bebe', 'unisex'],
    {'hwayej', 'sbabet', 'accessoires', 'sghar', 'maquillage', 'sport'},
  ),
  material(
    [
      'coton', 'souf', 'jeld', 'hrir', 'lin', 'denim', 'velours', //
      'khchab', 'metal',
    ],
    {
      'hwayej', 'sbabet', 'accessoires', 'sghar', 'dar', 'bitnoum', 'sala', //
      'koujina', 'artisanat',
    },
  ),
  style(
    [
      'casual', 'chic', 'classique', 'sportif', 'vintage', 'moderne', //
      'traditionnel', 'oversize',
    ],
    {
      'hwayej', 'sbabet', 'accessoires', 'sghar', 'dar', 'bitnoum', 'sala', //
      'koujina', 'artisanat',
    },
  ),
  occasion(
    ['ers', 'aid', 'khedma', 'sahra', 'rentree', 'cadeau'],
    {
      'hwayej', 'sbabet', 'accessoires', 'sghar', 'maquillage', 'dar', //
      'koujina', 'ktob', 'artisanat',
    },
  ),
  season(
    ['sif', 'chta', 'rabi', 'khrif'],
    {'hwayej', 'sbabet', 'accessoires', 'sghar', 'bitnoum', 'sport'},
  ),
  extras([
    'fripe', 'promo', 'marque', 'faitmain', 'original', 'tounsi', 'limite', //
  ]);

  const TagGroup(this.tags, [this.categories]);

  final List<String> tags;

  /// The category groups these tags make sense for; null for all of them.
  final Set<String>? categories;

  bool appliesTo(String category) =>
      categories?.contains(groupOf(category)) ?? true;
}

/// Every tag id of the catalogue.
final List<String> allTags = List.unmodifiable([
  for (final group in TagGroup.values) ...group.tags,
]);

/// The tag groups to offer for [category], or every group without one.
List<TagGroup> tagGroupsFor(String? category) => [
  for (final group in TagGroup.values)
    if (category == null || group.appliesTo(category)) group,
];

final RegExp _tagEdges = RegExp(r'^[\s#]+|[\s#]+$');

/// Trimmed, lower case, without `#` or duplicates, [maxTags] at most, in the
/// order given. Same rules as the `items_tags` trigger in SQL.
List<String> normalizeTags(Iterable<String> tags) => {
  for (final t in tags)
    if (t.toLowerCase().replaceAll(_tagEdges, '') case final tag
        when tag.isNotEmpty)
      tag,
}.take(maxTags).toList();

/// Splits ticked [tags] the way a filter reads them: one of each inner list
/// is enough, and every inner list must be met (coton or souf, and sif).
/// Tags outside the catalogue share one list.
List<List<String>> tagFilterGroups(Iterable<String> tags) {
  final byGroup = <TagGroup?, List<String>>{};
  for (final tag in tags) {
    final group = TagGroup.values
        .where((g) => g.tags.contains(tag))
        .firstOrNull;
    byGroup.putIfAbsent(group, () => []).add(tag);
  }
  return byGroup.values.toList();
}

/// Whether [tags] has one tag of each of [groups] (`tagFilterGroups`).
bool matchesTagGroups(List<String> tags, List<List<String>> groups) =>
    groups.every((group) => group.any(tags.contains));
