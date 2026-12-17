// Flutter imports:
import 'package:flutter/material.dart';

void showSnackBar({required BuildContext context, required String message}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(SnackBar(
    showCloseIcon: true,
    closeIconColor: scheme.onInverseSurface,
    content: Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onInverseSurface,
      ),
      textAlign: TextAlign.center,
    ),
    backgroundColor: scheme.inverseSurface,
    width: 340,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12))),
    behavior: SnackBarBehavior.floating,
  ));
}
