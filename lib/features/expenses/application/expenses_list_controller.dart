import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/expenses_repository.dart';
import '../domain/expense.dart';

final expensesListControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<
        ExpensesListController, List<Expense>, String>(
  ExpensesListController.new,
);

class ExpensesListController
    extends AutoDisposeFamilyAsyncNotifier<List<Expense>, String> {
  @override
  Future<List<Expense>> build(String groupId) async {
    final repo = ref.read(expensesRepositoryProvider);
    return repo.fetchGroupExpenses(groupId);
  }

  Future<void> refresh() async {
    final groupId = arg;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(expensesRepositoryProvider);
      return repo.fetchGroupExpenses(groupId);
    });
  }
}
