import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../view_models/sync_listener_viewmodel.dart';

/// Tells sync when the app is in the foreground and opens the page that a
/// setup link leads to.
class SyncListener extends StatefulWidget {
  const SyncListener({
    super.key,
    required this.viewModel,
    required this.router,
    required this.onError,
    required this.child,
  });

  final SyncListenerViewModel viewModel;
  final GoRouter router;
  final void Function(BuildContext context, Exception error) onError;
  final Widget child;

  @override
  State<SyncListener> createState() => _SyncListenerState();
}

class _SyncListenerState extends State<SyncListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => widget.viewModel.setForeground(true),
      onHide: () => widget.viewModel.setForeground(false),
    );
    widget.viewModel.addListener(_onChange);
    _onChange();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onChange);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onChange() => unawaited(_openLink());

  Future<void> _openLink() async {
    final target = await widget.viewModel.openLink();
    if (target == null || !mounted) return;
    // The router first has to leave the unlock screen.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _show(target))
      ..ensureVisualUpdate();
  }

  void _show(Result<ServerLinkTarget> target) {
    if (!mounted) return;
    switch (target) {
      case Ok(value: ServerLinkTarget.setUp):
        unawaited(_setUp());
      case Ok(value: ServerLinkTarget.sync):
        _openSync();
      case Error(:final error):
        final context =
            widget.router.routerDelegate.navigatorKey.currentContext;
        if (context != null) widget.onError(context, error);
    }
  }

  Future<void> _setUp() async {
    if (_isDesktop) return widget.router.go(Routes.setUpSync);
    final isOn = await widget.router.push<bool>(Routes.setUpSync);
    if (isOn == true && mounted) _openSync();
  }

  void _openSync() => _isDesktop
      ? widget.router.go(Routes.sync)
      : unawaited(widget.router.push(Routes.sync));

  static bool get _isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => widget.child;
}
