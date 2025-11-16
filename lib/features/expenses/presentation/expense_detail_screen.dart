import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/api_error_view.dart';
import '../../auth/application/auth_controller.dart';
import '../application/expense_details_controller.dart';

class ExpenseDetailScreen extends ConsumerWidget {
  const ExpenseDetailScreen({
    super.key,
    required this.groupId,
    required this.expenseId,
  });

  final String groupId;
  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(
      expenseDetailsControllerProvider(
        ExpenseRequest(groupId: groupId, expenseId: expenseId),
      ),
    );
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense details'),
      ),
      body: expenseAsync.when(
        data: (expense) {
          final meId = authState.user?.id;
          final isPayer = expense.payerUserId == meId;
          double? youOwe;
          double? youAreOwed;

          if (meId != null) {
            if (isPayer) {
              youAreOwed = expense.participants
                  .where((p) => p.userId != meId)
                  .fold<double>(0.0, (sum, p) => sum + p.amountOwed);
            } else {
              final mine = expense.participants
                  .where((p) => p.userId == meId)
                  .fold<double>(0.0, (sum, p) => sum + p.amountOwed);
              if (mine > 0) youOwe = mine;
            }
          }

          final theme = Theme.of(context);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.description,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('Paid by ${expense.payerName}'),
                      const SizedBox(height: 8),
                      Text(
                        expense.totalAmount.toStringAsFixed(2),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (youOwe != null)
                        Text(
                          'You owe ${youOwe.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (youAreOwed != null)
                        Text(
                          'You are owed ${youAreOwed.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Participants',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...expense.participants.map(
                (p) => ListTile(
                  title: Text(p.name),
                  trailing: Text(p.amountOwed.toStringAsFixed(2)),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: AppLoader()),
        error: (err, _) => ApiErrorView(
          error: err,
          onRetry: () => ref.refresh(
            expenseDetailsControllerProvider(
              ExpenseRequest(groupId: groupId, expenseId: expenseId),
            ),
          ),
        ),
      ),
    );
  }
}
