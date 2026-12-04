import 'package:flutter/material.dart';

enum AppSnackBarType { success, error, warning, info }

class AppSnackBar {
  const AppSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    SnackBarAction? action,
  }) {
    final scheme = Theme.of(context).colorScheme;

    final (Color background, Color foreground) = switch (type) {
      AppSnackBarType.success => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      AppSnackBarType.error => (
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
      AppSnackBarType.warning => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      AppSnackBarType.info => (
          scheme.surfaceContainerHighest,
          scheme.onSurface,
        ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: foreground)),
          backgroundColor: background,
          action: action,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static void success(BuildContext context, String message) {
    show(context, message, type: AppSnackBarType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message, type: AppSnackBarType.error);
  }

  static void warning(BuildContext context, String message) {
    show(context, message, type: AppSnackBarType.warning);
  }

  static void info(BuildContext context, String message) {
    show(context, message, type: AppSnackBarType.info);
  }
}
