import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/catalog/categories.dart';

/// One icon per category group; subcategories use their group's.
const Map<String, IconData> categoryIcons = {
  'hwayej': Icons.checkroom,
  'sbabet': Icons.directions_run,
  'accessoires': Icons.watch_outlined,
  'sghar': Icons.child_friendly_outlined,
  'maquillage': Icons.face_retouching_natural,
  'electronique': Icons.headphones,
  'electromenager': Icons.kitchen_outlined,
  'dar': Icons.chair_outlined,
  'bitnoum': Icons.bed_outlined,
  'sala': Icons.weekend_outlined,
  'koujina': Icons.restaurant_outlined,
  'sport': Icons.sports_soccer,
  'ktob': Icons.menu_book_outlined,
  'artisanat': Icons.handyman_outlined,
};

IconData categoryIcon(String category) =>
    categoryIcons[groupOf(category)] ?? Icons.category_outlined;
