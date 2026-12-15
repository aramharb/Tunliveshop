import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/finance/domain/finance.dart';

part 'finance_providers.g.dart';

/// The signed-in seller's expenses, newest first (P2-07).
@riverpod
Stream<List<Expense>> sellerExpenses(Ref ref) {
  final sellerId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (sellerId == null) return Stream.value(const []);
  return ref.watch(financeRepositoryProvider).watchExpenses(sellerId);
}
