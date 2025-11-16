import 'package:flutter/material.dart';

import '../api/api_error.dart';

class ApiErrorView extends StatelessWidget {
  const ApiErrorView({
    super.key,
    required this.error,
    this.onRetry,
    this.fallbackMessage = 'Something went wrong. Please try again.',
  });

  final Object error;
  final VoidCallback? onRetry;
  final String fallbackMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String message;

    if (error is ApiError) {
      message = (error as ApiError).message;
    } else if (error is String) {
      message = error as String;
    } else {
      message = fallbackMessage;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: theme.colorScheme.error,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
