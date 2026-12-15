import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Image for a stored photo: a web address once uploaded, otherwise a local
/// file picked in mock mode. Null when there is no photo.
ImageProvider? photoImage(String? pathOrUrl) {
  if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
  if (pathOrUrl.startsWith('http')) {
    return CachedNetworkImageProvider(pathOrUrl);
  }
  return FileImage(File(pathOrUrl));
}
