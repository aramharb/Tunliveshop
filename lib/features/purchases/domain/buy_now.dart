import 'package:souk_live/features/purchases/domain/purchase.dart';

/// How many buyers the seller sees per unit, in the order they pressed Buy
/// (scope 18.1): the buyer holding the unit, then up to 2 backups to call if
/// the first one does not confirm.
const int buyersShownPerProduct = 3;

/// Backups kept once the stock is gone.
const int maxBackups = buyersShownPerProduct - 1;

/// Result of pressing Buy Now on a product.
sealed class BuyNowDecision {
  const BuyNowDecision();
}

/// The buyer already pressed for this product: nothing new is stored.
final class AlreadyInLine extends BuyNowDecision {
  const AlreadyInLine(this.purchase);
  final Purchase purchase;
}

/// A new purchase at [position], holding a unit or waiting as a backup.
final class NewInLine extends BuyNowDecision {
  const NewInLine({required this.position, required this.status});
  final int position;
  final PurchaseStatus status;
}

/// No unit left and the line of backups is full.
final class SoldOut extends BuyNowDecision {
  const SoldOut();
}

/// Decides a Buy Now press. The backend runs the same rule inside one
/// transaction, so two buyers can never hold the last unit (scope 4.3).
///
/// [line] is every purchase of this product in this live; [stock] is the
/// number of units still free.
BuyNowDecision decideBuyNow({
  required String buyerId,
  required int stock,
  required List<Purchase> line,
}) {
  for (final p in line) {
    if (p.buyerId == buyerId && p.status != PurchaseStatus.released) {
      return AlreadyInLine(p);
    }
  }
  final nextPosition = line.isEmpty
      ? 1
      : line.map((p) => p.position).reduce((a, b) => a > b ? a : b) + 1;
  if (stock > 0) {
    return NewInLine(position: nextPosition, status: PurchaseStatus.reserved);
  }
  final backups = line.where((p) => p.status == PurchaseStatus.backup);
  if (backups.length >= maxBackups) return const SoldOut();
  return NewInLine(position: nextPosition, status: PurchaseStatus.backup);
}

/// The buyers who pressed Buy, in order, without the ones the seller passed
/// over: what the seller sees per product (holders first by position, then
/// backups).
List<Purchase> buyersInLine(List<Purchase> line) =>
    line.where((p) => p.status != PurchaseStatus.released).toList()
      ..sort((a, b) => a.position.compareTo(b.position));

/// The backup who takes the unit when the seller passes a buyer over.
Purchase? nextBackup(List<Purchase> line) {
  final backups = line.where((p) => p.status == PurchaseStatus.backup).toList()
    ..sort((a, b) => a.position.compareTo(b.position));
  return backups.isEmpty ? null : backups.first;
}
