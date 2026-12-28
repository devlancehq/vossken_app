import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../view_models/auto_lock_viewmodel.dart';

/// Tells the auto-lock when the app is used or comes back into view.
class AutoLockListener extends StatefulWidget {
  const AutoLockListener({
    super.key,
    required this.viewModel,
    required this.child,
  });

  final AutoLockViewModel viewModel;
  final Widget child;

  @override
  State<AutoLockListener> createState() => _AutoLockListenerState();
}

class _AutoLockListenerState extends State<AutoLockListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => widget.viewModel.appShown(),
    );
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _lifecycle.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    widget.viewModel.activity();
    return false;
  }

  void _onPointer(PointerEvent event) => widget.viewModel.activity();

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointer,
      onPointerMove: _onPointer,
      onPointerSignal: _onPointer,
      onPointerPanZoomUpdate: _onPointer,
      child: widget.child,
    );
  }
}
