import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../groups/domain/group.dart';
import '../../../core/widgets/api_error_snackbar.dart';
import '../application/add_edit_expense_controller.dart';
import '../data/expenses_repository.dart';
import '../domain/expense.dart';

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  const AddEditExpenseScreen({
    super.key,
    required this.groupId,
    required this.currencyCode,
    this.initialExpense,
    this.groupDetails,
    this.currentUserId,
  });

  final String groupId;
  final String currencyCode;
  final Expense? initialExpense;
  final GroupDetails? groupDetails;
  final String? currentUserId;

  @override
  ConsumerState<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  late AddEditExpenseState _state;
  late TextEditingController _descriptionCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _noteCtrl;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final members = widget.groupDetails?.members ?? <GroupMember>[];
    final args = AddEditExpenseArgs(
      groupId: widget.groupId,
      initialExpense: widget.initialExpense,
      members: members,
      currentUserId: widget.currentUserId,
    );
    _state = AddEditExpenseState.initial(args);
    _selectedDate = _state.paidOn;

    _descriptionCtrl = TextEditingController(text: _state.description);
    _amountCtrl = TextEditingController(
      text: _state.totalAmount == 0 ? '' : _state.totalAmount.toString(),
    );
    _categoryCtrl = TextEditingController(text: _state.category ?? '');
    _noteCtrl = TextEditingController(text: _state.note ?? '');
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _amountCtrl.dispose();
    _categoryCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.groupDetails?.members ?? <GroupMember>[];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialExpense == null ? 'Add expense' : 'Edit expense',
        ),
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () async {
            if (_currentStep == 0) {
              if (!_formKey.currentState!.validate()) return;
              setState(() {
                _state = _state.copyWith(
                  description: _descriptionCtrl.text.trim(),
                  totalAmount: double.tryParse(_amountCtrl.text.trim()) ?? 0,
                  paidOn: _selectedDate,
                  category: _categoryCtrl.text.trim().isEmpty
                      ? null
                      : _categoryCtrl.text.trim(),
                  note: _noteCtrl.text.trim().isEmpty
                      ? null
                      : _noteCtrl.text.trim(),
                );
                _currentStep = 1;
              });
            } else if (_currentStep == 1) {
              if (_state.payerUserId == null && members.isNotEmpty) {
                setState(() {
                  _state = _state.copyWith(payerUserId: members.first.userId);
                });
              }
              setState(() {
                _currentStep = 2;
              });
            } else if (_currentStep == 2) {
              setState(() {
                _currentStep = 3;
              });
            } else {
              if (!_state.validateSplits()) {
                showApiErrorSnackBar(
                  context,
                  'Check split amounts: they must match total.',
                  fallbackMessage:
                      'Check split amounts: they must match total.',
                );
                return;
              }

              final repo = ref.read(expensesRepositoryProvider);
              final participants = _state.buildParticipants();

              try {
                if (widget.initialExpense == null) {
                  await repo.createExpense(
                    groupId: widget.groupId,
                    description: _state.description,
                    totalAmount: _state.totalAmount,
                    paidOn: _state.paidOn,
                    category: _state.category,
                    note: _state.note,
                    splitType: _state.splitType,
                    payerUserId: _state.payerUserId ?? members.first.userId,
                    participants: participants,
                  );
                } else {
                  await repo.updateExpense(
                    groupId: widget.groupId,
                    expenseId: widget.initialExpense!.id,
                    description: _state.description,
                    totalAmount: _state.totalAmount,
                    paidOn: _state.paidOn,
                    category: _state.category,
                    note: _state.note,
                    splitType: _state.splitType,
                    payerUserId: _state.payerUserId ?? members.first.userId,
                    participants: participants,
                  );
                }

                if (mounted) Navigator.of(context).pop();
              } catch (e) {
                if (!mounted) return;
                showApiErrorSnackBar(context, e);
              }
            }
          },
          onStepCancel: () {
            if (_currentStep == 0) {
              Navigator.of(context).pop();
            } else {
              setState(() {
                _currentStep -= 1;
              });
            }
          },
          steps: [
            Step(
              title: const Text('Basic info'),
              isActive: _currentStep >= 0,
              content: _buildBasicInfoStep(theme),
            ),
            Step(
              title: const Text('Payer'),
              isActive: _currentStep >= 1,
              content: _buildPayerStep(members, theme),
            ),
            Step(
              title: const Text('Participants & split'),
              isActive: _currentStep >= 2,
              content: _buildParticipantsStep(members, theme),
            ),
            Step(
              title: const Text('Amounts'),
              isActive: _currentStep >= 3,
              content: _buildAmountsStep(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _descriptionCtrl,
          decoration: const InputDecoration(
            labelText: 'Title',
            hintText: 'Chai at Tapri',
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Title is required' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Total amount',
            prefixText: '${widget.currencyCode} ',
          ),
          validator: (v) {
            final value = double.tryParse(v ?? '');
            if (value == null || value <= 0) return 'Enter a valid amount';
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('Paid on'),
            const SizedBox(width: 16),
            TextButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(
                '${_selectedDate.day.toString().padLeft(2, '0')}/'
                '${_selectedDate.month.toString().padLeft(2, '0')}/'
                '${_selectedDate.year}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _categoryCtrl,
          decoration: const InputDecoration(
            labelText: 'Category (optional)',
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
          ),
        ),
      ],
    );
  }

  Widget _buildPayerStep(List<GroupMember> members, ThemeData theme) {
    if (members.isEmpty) {
      return const Text('No members found in this group.');
    }

    return Column(
      children: members
          .map(
            (m) => RadioListTile<String>(
              value: m.userId,
              groupValue: _state.payerUserId ?? members.first.userId,
              title: Text(m.name),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _state = _state.copyWith(payerUserId: value);
                });
              },
            ),
          )
          .toList(),
    );
  }

  Widget _buildParticipantsStep(List<GroupMember> members, ThemeData theme) {
    if (members.isEmpty) {
      return const Text('No members to split with.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Equal'),
              selected: _state.splitType == ExpenseSplitType.equal,
              onSelected: (_) {
                setState(() {
                  _state = _state.copyWith(splitType: ExpenseSplitType.equal);
                });
              },
            ),
            ChoiceChip(
              label: const Text('%'),
              selected: _state.splitType == ExpenseSplitType.percentage,
              onSelected: (_) {
                setState(() {
                  _state =
                      _state.copyWith(splitType: ExpenseSplitType.percentage);
                });
              },
            ),
            ChoiceChip(
              label: const Text('Shares'),
              selected: _state.splitType == ExpenseSplitType.shares,
              onSelected: (_) {
                setState(() {
                  _state = _state.copyWith(splitType: ExpenseSplitType.shares);
                });
              },
            ),
            ChoiceChip(
              label: const Text('Exact'),
              selected: _state.splitType == ExpenseSplitType.exact,
              onSelected: (_) {
                setState(() {
                  _state = _state.copyWith(splitType: ExpenseSplitType.exact);
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._state.participants.map(
          (p) => CheckboxListTile(
            value: p.included,
            title: Text(p.member.name),
            onChanged: (value) {
              setState(() {
                _state = _state.copyWith(
                  participants: _state.participants
                      .map(
                        (x) => x.member.userId == p.member.userId
                            ? x.copyWith(included: value ?? false)
                            : x,
                      )
                      .toList(),
                );
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAmountsStep(ThemeData theme) {
    return Column(
      children: _state.participants
          .where((p) => p.included)
          .map(
            (p) {
              if (_state.splitType == ExpenseSplitType.equal) {
                final each =
                    _state.totalAmount / _state.participants.where((e) => e.included).length;
                return ListTile(
                  title: Text(p.member.name),
                  trailing: Text(each.toStringAsFixed(2)),
                );
              }

              final controller = TextEditingController();
              if (_state.splitType == ExpenseSplitType.percentage) {
                controller.text =
                    p.percentage == 0 ? '' : p.percentage.toStringAsFixed(2);
              } else if (_state.splitType == ExpenseSplitType.shares) {
                controller.text = p.shares.toString();
              } else {
                controller.text =
                    p.exactAmount == 0 ? '' : p.exactAmount.toStringAsFixed(2);
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(child: Text(p.member.name)),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: controller,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: _state.splitType == ExpenseSplitType.percentage
                              ? '%'
                              : _state.splitType == ExpenseSplitType.shares
                                  ? 'Shares'
                                  : 'Amount',
                        ),
                        onChanged: (value) {
                          setState(() {
                            _state = _state.copyWith(
                              participants: _state.participants
                                  .map(
                                    (x) => x.member.userId == p.member.userId
                                        ? x.copyWith(
                                            percentage: _state.splitType ==
                                                    ExpenseSplitType.percentage
                                                ? double.tryParse(value) ?? 0
                                                : x.percentage,
                                            shares: _state.splitType ==
                                                    ExpenseSplitType.shares
                                                ? int.tryParse(value) ?? 0
                                                : x.shares,
                                            exactAmount: _state.splitType ==
                                                    ExpenseSplitType.exact
                                                ? double.tryParse(value) ?? 0
                                                : x.exactAmount,
                                          )
                                        : x,
                                  )
                                  .toList(),
                            );
                          });
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          )
          .toList(),
    );
  }
}
