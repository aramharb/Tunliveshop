import 'package:material_ui/material_ui.dart';

/// The rounded box of a filled field, with the small label inside it.
///
/// [OutlineInputBorder] floats the label on the top edge, where a field
/// without a visible border shows it half outside its box. This border keeps
/// the same shape and line but reports [isOutline] false, so the label stays
/// inside, above the text, and the line has no gap for it.
class FilledFieldBorder extends OutlineInputBorder {
  const FilledFieldBorder({
    super.borderSide = BorderSide.none,
    super.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  bool get isOutline => false;

  @override
  FilledFieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => FilledFieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  FilledFieldBorder scale(double t) => FilledFieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  // Without these, the change between two states would be drawn as a plain
  // outline, with a gap for the label.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is FilledFieldBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FilledFieldBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  static FilledFieldBorder _lerp(
    FilledFieldBorder a,
    FilledFieldBorder b,
    double t,
  ) => FilledFieldBorder(
    borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
    borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
  );

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
