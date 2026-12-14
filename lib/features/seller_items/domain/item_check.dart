import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_check.freezed.dart';

/// The seller's check of one item before a given live (rule FE-20).
@freezed
abstract class ItemCheck with _$ItemCheck {
  const factory ItemCheck({
    required String itemId,
    required String liveId,
    @Default(false) bool photoOk,
    @Default(false) bool priceOk,
    @Default(false) bool sizeOk,
    @Default(false) bool conditionOk,
    @Default(false) bool stockOk,
  }) = _ItemCheck;

  const ItemCheck._();

  bool get isComplete => photoOk && priceOk && sizeOk && conditionOk && stockOk;
}

/// "Go live" is allowed only with at least one fully checked item.
bool canGoLive(Iterable<ItemCheck> checks) => checks.any((c) => c.isComplete);

/// Only fully checked items can be pinned during the live.
bool canPin(String itemId, Iterable<ItemCheck> checks) =>
    checks.any((c) => c.itemId == itemId && c.isComplete);
