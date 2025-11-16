import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/application/auth_controller.dart';
import '../domain/expense.dart';

class ExpensesRepository {
  ExpensesRepository({
    required this.apiClient,
  });

  final ApiClient apiClient;

  Future<List<Expense>> fetchGroupExpenses(String groupId) async {
    final resp = await apiClient.get<List<dynamic>>('/groups/$groupId/expenses');
    final data = resp.data ?? <dynamic>[];
    return data
        .map((j) => Expense.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<Expense> fetchExpense({
    required String groupId,
    required String expenseId,
  }) async {
    final resp =
        await apiClient.get<Map<String, dynamic>>('/groups/$groupId/expenses/$expenseId');
    return Expense.fromJson(resp.data ?? <String, dynamic>{});
  }

  Future<Expense> createExpense({
    required String groupId,
    required String description,
    required double totalAmount,
    required DateTime paidOn,
    String? category,
    String? note,
    required ExpenseSplitType splitType,
    required String payerUserId,
    required List<ExpenseParticipant> participants,
  }) async {
    final resp = await apiClient.post<Map<String, dynamic>>(
      '/groups/$groupId/expenses',
      data: {
        'description': description,
        'totalAmount': totalAmount,
        'paidOn': paidOn.toIso8601String(),
        'category': category,
        'note': note,
        'splitType': _splitTypeToApi(splitType),
        'payerUserId': payerUserId,
        'participants': participants
            .map(
              (p) => {
                'userId': p.userId,
                'amountOwed': p.amountOwed,
              },
            )
            .toList(),
      },
    );
    return Expense.fromJson(resp.data ?? <String, dynamic>{});
  }

  Future<Expense> updateExpense({
    required String groupId,
    required String expenseId,
    required String description,
    required double totalAmount,
    required DateTime paidOn,
    String? category,
    String? note,
    required ExpenseSplitType splitType,
    required String payerUserId,
    required List<ExpenseParticipant> participants,
  }) async {
    final resp = await apiClient.patch<Map<String, dynamic>>(
      '/groups/$groupId/expenses/$expenseId',
      data: {
        'description': description,
        'totalAmount': totalAmount,
        'paidOn': paidOn.toIso8601String(),
        'category': category,
        'note': note,
        'splitType': _splitTypeToApi(splitType),
        'payerUserId': payerUserId,
        'participants': participants
            .map(
              (p) => {
                'userId': p.userId,
                'amountOwed': p.amountOwed,
              },
            )
            .toList(),
      },
    );
    return Expense.fromJson(resp.data ?? <String, dynamic>{});
  }

  static String _splitTypeToApi(ExpenseSplitType type) {
    switch (type) {
      case ExpenseSplitType.percentage:
        return 'PERCENTAGE';
      case ExpenseSplitType.shares:
        return 'SHARES';
      case ExpenseSplitType.exact:
        return 'EXACT';
      case ExpenseSplitType.equal:
        return 'EQUAL';
    }
  }
}

final expensesRepositoryProvider = Provider<ExpensesRepository>((ref) {
  final authState = ref.watch(authControllerProvider);
  return ExpensesRepository(
    apiClient: ApiClient(
      baseUrl: 'https://your-backend-url.com',
      jwtProvider: () => authState.user?.jwt,
    ),
  );
});
