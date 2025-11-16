import '../../groups/domain/group.dart';
import '../domain/expense.dart';

class AddEditExpenseArgs {
  final String groupId;
  final Expense? initialExpense;
  final List<GroupMember> members;
  final String? currentUserId;

  const AddEditExpenseArgs({
    required this.groupId,
    required this.initialExpense,
    required this.members,
    required this.currentUserId,
  });
}

class ParticipantSplitState {
  final GroupMember member;
  final bool included;
  final double percentage;
  final int shares;
  final double exactAmount;

  const ParticipantSplitState({
    required this.member,
    required this.included,
    required this.percentage,
    required this.shares,
    required this.exactAmount,
  });

  ParticipantSplitState copyWith({
    bool? included,
    double? percentage,
    int? shares,
    double? exactAmount,
  }) {
    return ParticipantSplitState(
      member: member,
      included: included ?? this.included,
      percentage: percentage ?? this.percentage,
      shares: shares ?? this.shares,
      exactAmount: exactAmount ?? this.exactAmount,
    );
  }
}

class AddEditExpenseState {
  final String description;
  final double totalAmount;
  final DateTime paidOn;
  final String? category;
  final String? note;
  final String? payerUserId;
  final ExpenseSplitType splitType;
  final List<ParticipantSplitState> participants;

  const AddEditExpenseState({
    required this.description,
    required this.totalAmount,
    required this.paidOn,
    required this.category,
    required this.note,
    required this.payerUserId,
    required this.splitType,
    required this.participants,
  });

  factory AddEditExpenseState.initial(AddEditExpenseArgs args) {
    final now = DateTime.now();
    final defaultPayerId = args.initialExpense?.payerUserId ?? args.currentUserId;

    final participants = args.members
        .map(
          (m) => ParticipantSplitState(
            member: m,
            included: true,
            percentage: 0,
            shares: 1,
            exactAmount: 0,
          ),
        )
        .toList();

    return AddEditExpenseState(
      description: args.initialExpense?.description ?? '',
      totalAmount: args.initialExpense?.totalAmount ?? 0,
      paidOn: args.initialExpense?.paidOn ?? now,
      category: args.initialExpense?.category,
      note: args.initialExpense?.note,
      payerUserId: defaultPayerId,
      splitType: args.initialExpense?.splitType ?? ExpenseSplitType.equal,
      participants: participants,
    );
  }

  AddEditExpenseState copyWith({
    String? description,
    double? totalAmount,
    DateTime? paidOn,
    String? category,
    String? note,
    String? payerUserId,
    ExpenseSplitType? splitType,
    List<ParticipantSplitState>? participants,
  }) {
    return AddEditExpenseState(
      description: description ?? this.description,
      totalAmount: totalAmount ?? this.totalAmount,
      paidOn: paidOn ?? this.paidOn,
      category: category ?? this.category,
      note: note ?? this.note,
      payerUserId: payerUserId ?? this.payerUserId,
      splitType: splitType ?? this.splitType,
      participants: participants ?? this.participants,
    );
  }

  bool validateSplits() {
    final included = participants.where((p) => p.included).toList(growable: false);
    if (included.isEmpty) return false;

    if (splitType == ExpenseSplitType.percentage) {
      final sum = included.fold<double>(0.0, (s, p) => s + p.percentage);
      return (sum - 100).abs() < 0.01;
    }

    if (splitType == ExpenseSplitType.exact) {
      final sum = included.fold<double>(0.0, (s, p) => s + p.exactAmount);
      return (sum - totalAmount).abs() < 0.01;
    }

    if (splitType == ExpenseSplitType.shares) {
      final totalShares = included.fold<int>(0, (s, p) => s + p.shares);
      return totalShares > 0;
    }

    return true;
  }

  List<ExpenseParticipant> buildParticipants() {
    final included = participants.where((p) => p.included).toList(growable: false);

    if (splitType == ExpenseSplitType.equal) {
      final each = totalAmount / included.length;
      return included
          .map(
            (p) => ExpenseParticipant(
              userId: p.member.userId,
              name: p.member.name,
              amountOwed: each,
            ),
          )
          .toList();
    }

    if (splitType == ExpenseSplitType.percentage) {
      return included
          .map(
            (p) => ExpenseParticipant(
              userId: p.member.userId,
              name: p.member.name,
              amountOwed: totalAmount * p.percentage / 100,
            ),
          )
          .toList();
    }

    if (splitType == ExpenseSplitType.shares) {
      final totalShares =
          included.fold<int>(0, (s, p) => s + (p.shares <= 0 ? 1 : p.shares));
      return included
          .map(
            (p) => ExpenseParticipant(
              userId: p.member.userId,
              name: p.member.name,
              amountOwed:
                  totalAmount * (p.shares <= 0 ? 1 : p.shares) / totalShares,
            ),
          )
          .toList();
    }

    return included
        .map(
          (p) => ExpenseParticipant(
            userId: p.member.userId,
            name: p.member.name,
            amountOwed: p.exactAmount,
          ),
        )
        .toList();
  }
}
