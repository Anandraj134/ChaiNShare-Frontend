import 'package:flutter/material.dart';

import '../api/api_error.dart';

void showApiErrorSnackBar(
  BuildContext context,
  Object error, {
  String fallbackMessage = 'Something went wrong. Please try again.',
}) {
  final message = error is ApiError ? error.message : fallbackMessage;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
}
