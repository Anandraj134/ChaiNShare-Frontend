import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/api_error_view.dart';
import '../../auth/application/auth_controller.dart';
import '../../groups/domain/group.dart';
import '../application/expenses_list_controller.dart';
import '../domain/expense.dart';
import 'add_edit_expense_screen.dart';
import 'expense_detail_screen.dart';

class GroupExpensesTab extends ConsumerWidget {
  const GroupExpensesTab({super.key, required this.group});

  final GroupDetails group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesListControllerProvider(group.id));
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: expensesAsync.when(
        data: (expenses) {
          if (expenses.isEmpty) {
            return const _EmptyExpensesState();
          }
          return RefreshIndicator(
            onRefresh: () => ref
                .read(expensesListControllerProvider(group.id).notifier)
                .refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];
                final isInvolved = expense.participants
                    .any((p) => p.userId == authState.user?.id);
                return _ExpenseTile(
                  expense: expense,
                  currencyCode: group.currencyCode,
                  isInvolved: isInvolved,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ExpenseDetailScreen(
                          groupId: group.id,
                          expenseId: expense.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: AppLoader()),
        error: (err, _) => ApiErrorView(
          error: err,
          onRetry: () => ref
              .read(expensesListControllerProvider(group.id).notifier)
              .refresh(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditExpenseScreen(
                groupId: group.id,
                currencyCode: group.currencyCode,
                groupDetails: group,
                currentUserId: authState.user?.id,
              ),
            ),
          );
          await ref
              .read(expensesListControllerProvider(group.id).notifier)
              .refresh();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }
}

class _EmptyExpensesState extends StatelessWidget {
  const _EmptyExpensesState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No expenses yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Start by adding the first chai, snack or bill for this group.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onBackground.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.currencyCode,
    required this.isInvolved,
    required this.onTap,
  });

  final Expense expense;
  final String currencyCode;
  final bool isInvolved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateText = '${expense.paidOn.day.toString().padLeft(2, '0')}/'
        '${expense.paidOn.month.toString().padLeft(2, '0')}/'
        '${expense.paidOn.year}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(expense.description),
        subtitle: Text('Paid by ${expense.payerName} · $dateText'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$currencyCode ${expense.totalAmount.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            if (isInvolved)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'You are in',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
