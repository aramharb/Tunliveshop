import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/text/arabizi.dart';

/// Categories and tags whose name, in any app language, is a typed word.
typedef LabelIds = ({Set<String> categories, Set<String> tags});

/// [LabelIds] by typed word, normalised as in [queryWords]. Sent with a
/// search because the server does not know the names the app shows.
typedef WordLabels = Map<String, LabelIds>;

/// The words of a search, normalised: `Robe  A7mar` is `robe`, `ahmar`.
List<String> queryWords(String query) => [
  for (final word in normalizeArabizi(query).split(' '))
    if (word.isNotEmpty) word,
];

/// Whether every one of [words] is somewhere in one product or live: in its
/// normalised [text], in a tag, or as the name of its category or of one of
/// its tags. Same rule as `matches_words()` in SQL.
bool matchesWords(
  List<String> words, {
  required String text,
  required String category,
  required List<String> tags,
  required WordLabels labels,
}) {
  final tagTexts = tags.map(normalizeArabizi).toList();
  return words.every((word) {
    if (text.contains(word) || tagTexts.any((t) => t.contains(word))) {
      return true;
    }
    final ids = labels[word];
    return ids != null &&
        (ids.categories.any((c) => matchesCategory(category, c)) ||
            tags.any(ids.tags.contains));
  });
}
