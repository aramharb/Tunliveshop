// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in seller's expenses, newest first (P2-07).

@ProviderFor(sellerExpenses)
final sellerExpensesProvider = SellerExpensesProvider._();

/// The signed-in seller's expenses, newest first (P2-07).

final class SellerExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          Stream<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $StreamProvider<List<Expense>> {
  /// The signed-in seller's expenses, newest first (P2-07).
  SellerExpensesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sellerExpensesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sellerExpensesHash();

  @$internal
  @override
  $StreamProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Expense>> create(Ref ref) {
    return sellerExpenses(ref);
  }
}

String _$sellerExpensesHash() => r'7c5bf67613889709ffbbd2ee716cb15998afdcdb';
