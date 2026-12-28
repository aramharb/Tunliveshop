import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/ui/category_icons.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Scope 18.6: the category and tag catalogues, their names and the words
/// that lead to them.
void main() {
  test('ids are unique and well formed; the first five groups remain', () {
    expect(Categories.groups, hasLength(14));
    expect(Categories.all, hasLength(14 + 89));
    expect(Categories.all.toSet(), hasLength(Categories.all.length));
    for (final id in Categories.all) {
      expect(id, matches(RegExp(r'^[a-z]+(\.[a-z]+)?$')));
    }
    expect(
      Categories.groups,
      containsAll(['hwayej', 'sbabet', 'maquillage', 'electronique', 'dar']),
    );
    expect(allTags.length, inInclusiveRange(35, 40));
    expect(allTags.toSet(), hasLength(allTags.length));
    for (final tag in allTags) {
      expect(tag, matches(RegExp(r'^[a-z]+$')));
    }
  });

  test('every group has an icon and at least the extra tags', () {
    expect(categoryIcons.keys.toSet(), Categories.groups.toSet());
    for (final group in Categories.groups) {
      expect(tagGroupsFor(group), contains(TagGroup.extras));
    }
    // Tag groups name only groups that exist.
    for (final g in TagGroup.values) {
      expect(Categories.groups, containsAll(g.categories ?? const <String>{}));
    }
    expect(
      tagGroupsFor('electronique.telephone'),
      isNot(contains(TagGroup.season)),
    );
    expect(tagGroupsFor('hwayej.robe'), TagGroup.values);
    expect(tagGroupsFor(null), TagGroup.values);
  });

  for (final language in AppLanguage.values) {
    test('every category and tag has a name in ${language.name}', () {
      final l10n = lookupAppLocalizations(language.locale);
      for (final id in Categories.all) {
        expect(l10n.categoryName(id.replaceAll('.', '_')).trim(), isNotEmpty);
        expect(categoryLabel(l10n, id), isNot(id), reason: id);
      }
      for (final tag in allTags) {
        expect(l10n.tagName(tag).trim(), isNotEmpty, reason: tag);
      }
      // Anything else shows as it was saved.
      expect(categoryLabel(l10n, 'women'), 'women');
      expect(tagLabel(l10n, 'my tag'), 'my tag');
    });
  }

  test('a group finds its leaves, a leaf only itself', () {
    expect(matchesCategory('hwayej', 'hwayej'), isTrue);
    expect(matchesCategory('hwayej.robe', 'hwayej'), isTrue);
    expect(matchesCategory('hwayejx', 'hwayej'), isFalse);
    expect(matchesCategory('hwayej.robe', 'hwayej.robe'), isTrue);
    expect(matchesCategory('hwayej.jupe', 'hwayej.robe'), isFalse);
    expect(matchesCategory('hwayej', 'hwayej.robe'), isFalse);
    expect(groupOf('hwayej.robe'), 'hwayej');
    expect(groupOf('hwayej'), 'hwayej');
  });

  test('tags are cleaned: #, case, spaces, duplicates, 10 at most', () {
    expect(normalizeTags([' #Sif ', 'sif', '#', '', 'COTON']), [
      'sif',
      'coton',
    ]);
    expect(normalizeTags([for (var i = 0; i < 12; i++) 't$i']), hasLength(10));
  });

  test('ticked tags: or inside a group, and between groups', () {
    final two = tagFilterGroups(['coton', 'souf']);
    expect(matchesTagGroups(['coton'], two), isTrue);
    expect(matchesTagGroups(['souf'], two), isTrue);
    expect(matchesTagGroups(['sif'], two), isFalse);
    final both = tagFilterGroups(['coton', 'sif']);
    expect(matchesTagGroups(['coton'], both), isFalse);
    expect(matchesTagGroups(['sif', 'coton'], both), isTrue);
    expect(matchesTagGroups(const [], tagFilterGroups(const [])), isTrue);
  });

  test('a word leads to categories and tags in any language', () {
    final index = LabelIndex();
    Set<String> categories(String q) =>
        index.resolve(q).values.single.categories;
    for (final word in ['trousers', 'Pantalon', 'mrawel', 'سراويل', 'trou']) {
      expect(categories(word), contains('hwayej.mrawel'), reason: word);
    }
    expect(categories('clothes'), contains('hwayej'));
    // Under 3 characters only the exact word counts.
    expect(categories('tv'), contains('electronique.tv'));
    expect(categories('tr'), isEmpty);
    expect(categories('t-shirt'), contains('hwayej.tricou'));
    // The middle of a word does not count.
    expect(categories('ousers'), isEmpty);
    expect(index.resolve('3ers').values.single.tags, contains('ers'));
    expect(index.resolve('wedding').values.single.tags, contains('ers'));
    expect(index.resolve('bit noum').keys, ['bit', 'noum']);
  });
}
