import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows a short message at the bottom of the screen (replaces the previous one).
void showMessage(
  BuildContext context,
  String text, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 3),
      action: (actionLabel != null && onAction != null)
          ? SnackBarAction(
              label: actionLabel,
              textColor: AppColors.babyPink,
              onPressed: onAction,
            )
          : null,
    ),
  );
}
