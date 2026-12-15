import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/finance/domain/finance.dart';

/// The seller's expenses (P2-07). Order amounts come from the orders.
abstract interface class FinanceRepository {
  /// Newest first.
  Stream<List<Expense>> watchExpenses(String sellerId);

  /// 0.001 to 100 000 DT, a note up to 200 characters
  /// ([RuleCode.invalidRequest]).
  Future<Result<Expense>> addExpense({
    required String sellerId,
    required ExpenseCategory category,
    required int amountMillimes,
    required DateTime spentOn,
    String? note,
  });

  Future<Result<void>> deleteExpense({
    required String expenseId,
    required String sellerId,
  });
}
