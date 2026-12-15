import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/finance/data/finance_repository.dart';
import 'package:souk_live/features/finance/domain/finance.dart';

class FakeFinanceRepository implements FinanceRepository {
  FakeFinanceRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<Expense>> watchExpenses(String sellerId) => _db.watch(
    () =>
        _db.expenses.values.where((e) => e.sellerId == sellerId).toList()
          ..sort((a, b) => b.spentOn.compareTo(a.spentOn)),
  );

  @override
  Future<Result<Expense>> addExpense({
    required String sellerId,
    required ExpenseCategory category,
    required int amountMillimes,
    required DateTime spentOn,
    String? note,
  }) async {
    await _db.delay();
    final text = note?.trim() ?? '';
    if (amountMillimes < 1 ||
        amountMillimes > maxExpenseMillimes ||
        text.runes.length > 200) {
      return const Err(RuleFailure(RuleCode.invalidRequest));
    }
    final expense = Expense(
      id: 'ex-${_db.expenses.length + 1}',
      sellerId: sellerId,
      category: category,
      amountMillimes: amountMillimes,
      spentOn: DateTime(spentOn.year, spentOn.month, spentOn.day),
      note: text.isEmpty ? null : text,
    );
    _db.expenses[expense.id] = expense;
    _db.notify();
    return Ok(expense);
  }

  @override
  Future<Result<void>> deleteExpense({
    required String expenseId,
    required String sellerId,
  }) async {
    await _db.delay();
    final e = _db.expenses[expenseId];
    if (e == null || e.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    _db.expenses.remove(expenseId);
    _db.notify();
    return const Ok(null);
  }
}
