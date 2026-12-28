import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_seed.dart';

/// The picture of a category in lists and tiles.
IconData categoryIcon(String category) => switch (category) {
  Categories.clothes => Icons.checkroom,
  Categories.shoes => Icons.directions_run,
  Categories.beauty => Icons.face_retouching_natural,
  Categories.tech => Icons.headphones,
  Categories.home => Icons.chair_outlined,
  _ => Icons.category_outlined,
};
