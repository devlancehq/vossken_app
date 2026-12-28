import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Closes the sheet or dialog at [context] and opens [route] instead.
void openVaultWith(BuildContext context, String route) {
  final router = GoRouter.of(context);
  Navigator.of(context).pop();
  router.go(route);
}
