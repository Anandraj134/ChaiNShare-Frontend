import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/api_error_view.dart';
import '../../auth/application/auth_controller.dart';
import '../application/groups_list_controller.dart';
import '../application/join_group_controller.dart';
import '../domain/group.dart';
import 'create_group_screen.dart';
import 'group_details_screen.dart';

class GroupsListScreen extends ConsumerWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CreateGroupScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.input_outlined),
            onPressed: () {
              _showJoinGroupDialog(context, ref);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: groupsAsync.when(
        data: (groups) {
          if (groups.isEmpty) {
            return _EmptyGroupsState(
              onCreatePressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateGroupScreen(),
                  ),
                );
              },
              onJoinPressed: () {
                _showJoinGroupDialog(context, ref);
              },
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref
                .read(groupsListControllerProvider.notifier)
                .refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return _GroupTile(group: group);
              },
            ),
          );
        },
        loading: () => const Center(child: AppLoader()),
        error: (err, _) => ApiErrorView(
          error: err,
          onRetry: () => ref
              .read(groupsListControllerProvider.notifier)
              .refresh(),
        ),
      ),
    );
  }
}

class _EmptyGroupsState extends StatelessWidget {
  const _EmptyGroupsState({
    required this.onCreatePressed,
    required this.onJoinPressed,
  });

  final VoidCallback onCreatePressed;
  final VoidCallback onJoinPressed;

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
              Icons.groups_rounded,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No groups yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Create a group for your flatmates, trips or chai buddies, or join one with a code.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onBackground.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onCreatePressed,
              icon: const Icon(Icons.group_add_rounded),
              label: const Text('Create your first group'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onJoinPressed,
              icon: const Icon(Icons.input_outlined),
              label: const Text('Join with code'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.group});

  final GroupSummary group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balance = group.myBalance;
    final isPositive = balance >= 0;
    final balanceText = balance.toStringAsFixed(2);
    final balanceColor =
        isPositive ? Colors.green : theme.colorScheme.error;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(group.avatarEmoji ?? '🫖'),
        ),
        title: Text(group.name),
        subtitle: Text(group.currencyCode),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isPositive ? '+' : '-'}${group.currencyCode} $balanceText',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: balanceColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              isPositive ? 'They owe you' : 'You owe',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GroupDetailsScreen(groupId: group.id),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _showJoinGroupDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final codeCtrl = TextEditingController();
  final controller = ref.read(joinGroupControllerProvider.notifier);

  await showDialog(
    context: context,
    builder: (context) {
      final state = ref.watch(joinGroupControllerProvider);
      final isLoading = state.isLoading;

      return AlertDialog(
        title: const Text('Join group'),
        content: TextField(
          controller: codeCtrl,
          decoration: const InputDecoration(
            labelText: 'Invite code',
          ),
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
                    await controller.joinByCode(codeCtrl.text.trim());
                    if (context.mounted && !state.hasError) {
                      Navigator.of(context).pop();
                    }
                  },
            child: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Join'),
          ),
        ],
      );
    },
  );
}
