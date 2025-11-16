import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/api_error_view.dart';
import '../../auth/application/auth_controller.dart';
import '../application/group_details_controller.dart';
import '../domain/group.dart';
import 'group_details_header.dart';
import '../../expenses/presentation/group_expenses_tab.dart';

class GroupDetailsScreen extends ConsumerWidget {
  const GroupDetailsScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupAsync = ref.watch(groupDetailsControllerProvider(groupId));
    final authState = ref.watch(authControllerProvider);

    return groupAsync.when(
      data: (group) {
        final isOwner = authState.user?.id == group.ownerUserId;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(group.name),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Expenses'),
                  Tab(text: 'Members'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _GroupExpensesTabWrapper(group: group, isOwner: isOwner),
                _GroupMembersTab(group: group),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: AppLoader()),
      ),
      error: (err, _) => Scaffold(
        body: ApiErrorView(
          error: err,
          onRetry: () => ref.refresh(groupDetailsControllerProvider(groupId)),
        ),
      ),
    );
  }
}

class _GroupExpensesTabWrapper extends StatelessWidget {
  const _GroupExpensesTabWrapper({required this.group, required this.isOwner});

  final GroupDetails group;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GroupDetailsHeader(
          group: group,
          isOwner: isOwner,
        ),
        Expanded(
          child: GroupExpensesTab(group: group),
        ),
      ],
    );
  }
}

class _GroupMembersTab extends StatelessWidget {
  const _GroupMembersTab({required this.group});

  final GroupDetails group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final member = group.members[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text(member.name.isNotEmpty
                ? member.name.characters.first.toUpperCase()
                : '👤'),
          ),
          title: Text(member.name),
          subtitle: Text(member.email),
          trailing: member.isOwner
              ? Icon(
                  Icons.verified_user,
                  size: 18,
                  color: theme.colorScheme.primary,
                )
              : null,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemCount: group.members.length,
    );
  }
}
