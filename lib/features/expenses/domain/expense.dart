enum ExpenseStatus { active, deleted }

enum ExpenseSplitType { equal, percentage, shares, exact }

class ExpenseParticipant {
  final String userId;
  final String name;
  final double amountOwed;

  const ExpenseParticipant({
    required this.userId,
    required this.name,
    required this.amountOwed,
  });

  factory ExpenseParticipant.fromJson(Map<String, dynamic> json) {
    return ExpenseParticipant(
      userId: json['userId'].toString(),
      name: json['name'] as String? ?? '',
      amountOwed: (json['amountOwed'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Expense {
  final String id;
  final String groupId;
  final String description;
  final double totalAmount;
  final DateTime paidOn;
  final String? category;
  final String? note;
  final ExpenseSplitType splitType;
  final ExpenseStatus status;
  final String payerUserId;
  final String payerName;
  final List<ExpenseParticipant> participants;

  const Expense({
    required this.id,
    required this.groupId,
    required this.description,
    required this.totalAmount,
    required this.paidOn,
    required this.splitType,
    required this.status,
    required this.payerUserId,
    required this.payerName,
    required this.participants,
    this.category,
    this.note,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'].toString(),
      groupId: json['groupId'].toString(),
      description: json['description'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidOn: DateTime.parse(json['paidOn'] as String),
      category: json['category'] as String?,
      note: json['note'] as String?,
      splitType: _splitTypeFromApi(json['splitType'] as String?),
      status: _statusFromApi(json['status'] as String?),
      payerUserId: json['payerUserId'].toString(),
      payerName: json['payerName'] as String? ?? '',
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map(
            (p) => ExpenseParticipant.fromJson(
              p as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  static ExpenseSplitType _splitTypeFromApi(String? value) {
    switch (value) {
      case 'PERCENTAGE':
        return ExpenseSplitType.percentage;
      case 'SHARES':
        return ExpenseSplitType.shares;
      case 'EXACT':
        return ExpenseSplitType.exact;
      case 'EQUAL':
      default:
        return ExpenseSplitType.equal;
    }
  }

  static ExpenseStatus _statusFromApi(String? value) {
    switch (value) {
      case 'DELETED':
        return ExpenseStatus.deleted;
      case 'ACTIVE':
      default:
        return ExpenseStatus.active;
    }
  }
}
