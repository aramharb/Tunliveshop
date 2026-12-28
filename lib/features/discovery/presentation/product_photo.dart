import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/media/photo_image.dart';

/// A product photo that fills its box, or a neutral picture when there is
/// none or it does not load. [width] is the box width on screen: the photo is
/// decoded near that size, so a long feed stays light on a small phone.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({required this.url, required this.width, super.key});

  final String? url;
  final double width;

  /// The picture shown for [url] in a box of [width], at its reduced size.
  static ImageProvider? imageFor(
    BuildContext context,
    String? url,
    double width,
  ) {
    final image = photoImage(url);
    if (image == null) return null;
    // A margin, since a wide photo is cropped to the box.
    final pixels = width * MediaQuery.devicePixelRatioOf(context) * 1.5;
    return ResizeImage.resizeIfNeeded(pixels.round(), null, image);
  }

  @override
  Widget build(BuildContext context) {
    final image = imageFor(context, url, width);
    if (image == null) return const _NoPhoto();
    return ColoredBox(
      color: AppTheme.surface2,
      child: Image(
        image: image,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _NoPhoto(),
      ),
    );
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppTheme.surface2,
    child: Center(
      child: Icon(Icons.image_outlined, size: 48, color: Colors.white24),
    ),
  );
}
