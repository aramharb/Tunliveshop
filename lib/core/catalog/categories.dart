/// The product and live categories (scope 18.6): groups with subcategories.
///
/// An id is `<group>` or `<group>.<leaf>`, each part `[a-z]+`. A group alone
/// is a valid value: products and lives saved before the subcategories, or
/// whose seller did not pick one, keep it. The UI shows ids through
/// `categoryLabel`; the server compares them with `matches_category()`.
abstract final class Categories {
  static const String clothes = 'hwayej';
  static const String shoes = 'sbabet';
  static const String beauty = 'maquillage';
  static const String tech = 'electronique';
  static const String home = 'dar';

  /// Leaf names by group, both in display order.
  static const Map<String, List<String>> _tree = {
    clothes: [
      'robe', 'mrawel', 'jean', 'jupe', 'tricou', 'chemise', 'vestoett', //
      'kabbout', 'pull', 'costume', 'jebba', 'sport', 'pyjama', 'dakhili',
      'hijab',
    ],
    shoes: ['sbadri', 'sandale', 'botte', 'talon', 'claquette', 'mocassin'],
    'accessoires': [
      'sac', 'montre', 'bijoux', 'lunettes', 'foulard', 'ceinture', //
      'casquette', 'portefeuille',
    ],
    'sghar': ['bebe', 'bnet', 'wled', 'sbabet', 'jouets', 'poussette'],
    beauty: [
      'wejh', 'yeux', 'levres', 'ongles', 'parfum', 'peau', 'cheveux', //
    ],
    tech: [
      'telephone', 'casque', 'chargeur', 'montre', 'pc', 'tv', 'jeuxvideo', //
      'photo',
    ],
    'electromenager': ['frigo', 'machine', 'four', 'climatiseur', 'petit'],
    home: ['tapis', 'rideaux', 'lampe', 'decoration', 'mraya', 'jardin'],
    'bitnoum': [
      'lit', 'matelas', 'armoire', 'draps', 'couverture', 'oreiller', //
    ],
    'sala': ['canape', 'table', 'meubletv', 'chaise', 'coussin'],
    'koujina': ['fnajel', 'plats', 'casseroles', 'nappe', 'rangement'],
    'sport': ['equipement', 'velo', 'foot', 'camping'],
    'ktob': ['livres', 'fournitures', 'cartable', 'jeux'],
    'artisanat': ['fokhar', 'margoum', 'cuivre', 'bois'],
  };

  /// The group ids, in display order.
  static final List<String> groups = List.unmodifiable(_tree.keys);

  /// Every id: each group followed by its leaves.
  static final List<String> all = List.unmodifiable([
    for (final group in _tree.keys) ...[group, ...leavesOf(group)],
  ]);

  /// The full ids under [group] (`hwayej.robe`...), empty when unknown.
  static List<String> leavesOf(String group) => [
    for (final leaf in _tree[group] ?? const <String>[]) '$group.$leaf',
  ];
}

/// `hwayej` for `hwayej.robe` and for `hwayej`.
String groupOf(String id) => id.split('.').first;

/// Whether a product or live in category [value] is found by [filter]: a
/// group finds itself and everything under it, a leaf only itself.
bool matchesCategory(String value, String filter) =>
    value == filter || value.startsWith('$filter.');
