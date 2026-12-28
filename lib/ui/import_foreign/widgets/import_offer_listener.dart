import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../view_models/import_offer_viewmodel.dart';

/// Opens the import when another app sends its passwords.
class ImportOfferListener extends StatefulWidget {
  const ImportOfferListener({
    super.key,
    required this.viewModel,
    required this.router,
    required this.onError,
    required this.child,
  });

  final ImportOfferViewModel viewModel;
  final GoRouter router;
  final void Function(BuildContext context, Exception error) onError;
  final Widget child;

  @override
  State<ImportOfferListener> createState() => _ImportOfferListenerState();
}

class _ImportOfferListenerState extends State<ImportOfferListener> {
  bool _isScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_schedule);
    widget.router.routerDelegate.addListener(_schedule);
    _schedule();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_schedule);
    widget.router.routerDelegate.removeListener(_schedule);
    super.dispose();
  }

  void _schedule() {
    if (_isScheduled) return;
    _isScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isScheduled = false;
        if (mounted) _open();
      })
      ..ensureVisualUpdate();
  }

  void _open() {
    final pages = widget.router.routerDelegate.currentConfiguration;
    if (pages.isEmpty) return;
    final location = pages.last.matchedLocation;
    // An open import takes the offer by itself.
    if (location == Routes.importForeign || _mustStay(location)) return;
    switch (widget.viewModel.check()) {
      case null:
        break;
      case Ok():
        _isDesktop
            ? widget.router.go(Routes.importForeign)
            : unawaited(widget.router.push(Routes.importForeign));
      case Error(:final error):
        final context =
            widget.router.routerDelegate.navigatorKey.currentContext;
        if (context != null) widget.onError(context, error);
    }
  }

  /// Pages that lead on by themselves, show something only once or hold
  /// changes that would be lost. The offer waits until they are left.
  static bool _mustStay(String location) => switch (location) {
    Routes.start ||
    Routes.unlock ||
    Routes.emergencyKit ||
    Routes.vaultJoined ||
    Routes.vaultRestored => true,
    Routes.newItem => _isDesktop,
    _ => _isDesktop && location.endsWith('/edit'),
  };

  static bool get _isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => widget.child;
}
