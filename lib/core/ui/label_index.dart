import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

part 'label_index.g.dart';

@Riverpod(keepAlive: true)
LabelIndex labelIndex(Ref ref) => LabelIndex();

/// Finds categories and tags by their names in every app language, so
/// "trousers", "pantalon" and "mrawel" all lead to `hwayej.mrawel`.
class LabelIndex {
  LabelIndex() {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final id in Categories.all) {
        _add(_categories, id, categoryLabel(l10n, id));
      }
      for (final id in allTags) {
        _add(_tags, id, tagLabel(l10n, id));
      }
    }
  }

  /// From this many normalised characters, the start of a word is enough.
  static const int minPrefix = 3;

  static final RegExp _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  final Map<String, Set<String>> _categories = {};
  final Map<String, Set<String>> _tags = {};

  static void _add(Map<String, Set<String>> index, String id, String label) {
    final text = normalizeArabizi(label);
    index.putIfAbsent(id, () => {}).addAll([
      // "t-shirts" can be typed whole, or by one of its parts.
      ...text.split(' '),
      ...text.split(_separators).where((w) => w.isNotEmpty),
    ]);
  }

  static Set<String> _find(Map<String, Set<String>> index, String word) => {
    for (final MapEntry(key: id, value: names) in index.entries)
      if (names.any(
        (name) =>
            word.length < minPrefix ? name == word : name.startsWith(word),
      ))
        id,
  };

  /// What one normalised [word] names.
  LabelIds find(String word) =>
      (categories: _find(_categories, word), tags: _find(_tags, word));

  /// What each word of a typed [query] names.
  WordLabels resolve(String query) => {
    for (final word in queryWords(query)) word: find(word),
  };
}
