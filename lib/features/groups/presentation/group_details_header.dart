import 'package:flutter/material.dart';

import '../domain/group.dart';

class GroupDetailsHeader extends StatelessWidget {
  const GroupDetailsHeader({
    super.key,
    required this.group,
    required this.isOwner,
  });

  final GroupDetails group;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balance = group.myBalance;
    final isPositive = balance >= 0;
    final balanceColor =
        isPositive ? Colors.green : theme.colorScheme.error;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  child: Text(group.avatarEmoji ?? '🫖'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    group.name,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (isOwner)
                  Icon(
                    Icons.verified_user,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
            if (group.description != null &&
                group.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                group.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Your balance',
                  style: theme.textTheme.bodyMedium,
                ),
                const Spacer(),
                Text(
                  '${group.currencyCode} ${balance.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: balanceColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
