import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shopping_mode.g.dart';

/// A seller sees the Seller Hub bar; with this on they shop like a buyer
/// (scope 14). Buyers always have the buyer bar.
@Riverpod(keepAlive: true)
class ShoppingMode extends _$ShoppingMode {
  @override
  bool build() => false;

  // A setter would read as a field; this is a mode switch.
  // ignore: use_setters_to_change_properties
  void set({required bool shopping}) => state = shopping;
}
