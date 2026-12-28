import 'package:material_ui/material_ui.dart';

/// The spacing of every page, sheet and dialog (owner, 28 Dec 2026): one gap
/// between fields, one side margin, one gap before the main button.
abstract final class AppSpacing {
  /// Between two fields, or a field and the control next to it.
  static const double field = 12;

  /// The side margins of a page.
  static const double page = 16;

  /// Before the main button of a form.
  static const double action = 24;

  static const Widget fieldGap = SizedBox(height: field);
  static const Widget actionGap = SizedBox(height: action);

  /// Inside a field that has only a hint: without a label there is no line to
  /// keep free above the text, so the text sits in the middle of the box.
  static const EdgeInsetsGeometry hintField = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 16,
  );

  /// The same for a dense field (`isDense: true`).
  static const EdgeInsetsGeometry hintFieldDense = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 12,
  );
}
