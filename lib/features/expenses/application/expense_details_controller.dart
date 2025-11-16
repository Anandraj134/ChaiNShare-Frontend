import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/expenses_repository.dart';
import '../domain/expense.dart';

class ExpenseRequest {
  final String groupId;
  final String expenseId;

  const ExpenseRequest({
    required this.groupId,
    required this.expenseId,
  });
}

final expenseDetailsControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<
        ExpenseDetailsController, Expense, ExpenseRequest>(
  ExpenseDetailsController.new,
);

class ExpenseDetailsController
    extends AutoDisposeFamilyAsyncNotifier<Expense, ExpenseRequest> {
  @override
  Future<Expense> build(ExpenseRequest arg) async {
    final repo = ref.read(expensesRepositoryProvider);
    return repo.fetchExpense(
      groupId: arg.groupId,
      expenseId: arg.expenseId,
    );
  }

  Future<void> refresh() async {
    final currentArg = arg;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(expensesRepositoryProvider);
      return repo.fetchExpense(
        groupId: currentArg.groupId,
        expenseId: currentArg.expenseId,
      );
    });
  }
}
