import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/colors.dart';

/// Shows [message] with a button above the bottom bars for a few seconds. The
/// returned callback takes it away earlier.
VoidCallback showActionMessageIos(
  BuildContext context, {
  required String message,
  required String action,
  required VoidCallback onAction,
}) {
  late final OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry
      ..remove()
      ..dispose();
  }

  final bottom = MediaQuery.paddingOf(context).bottom;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      bottom: bottom + 12,
      child: _Message(
        message: message,
        action: action,
        onAction: () {
          remove();
          onAction();
        },
        onDone: remove,
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
  return remove;
}

class _Message extends StatefulWidget {
  const _Message({
    required this.message,
    required this.action,
    required this.onAction,
    required this.onDone,
  });

  final String message;
  final String action;
  final VoidCallback onAction;
  final VoidCallback onDone;

  @override
  State<_Message> createState() => _MessageState();
}

class _MessageState extends State<_Message>
    with SingleTickerProviderStateMixin {
  static const _background = Color(0xF22C2C2E);
  static const _visibleFor = Duration(seconds: 6);

  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_fade.forward());
    _timer = Timer(_visibleFor, _leave);
  }

  void _leave() => unawaited(
    _fade.reverse().then((_) {
      if (mounted) widget.onDone();
    }),
  );

  @override
  void dispose() {
    _timer.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final style = theme.textTheme.textStyle.copyWith(fontSize: 15);
    return FadeTransition(
      opacity: _fade,
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: 16),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.message,
                    style: style.copyWith(color: CupertinoColors.white),
                  ),
                ),
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size.square(44),
              onPressed: widget.onAction,
              child: Text(
                widget.action,
                style: style.copyWith(
                  // The background is dark in both themes.
                  color: VosskenColorSchemes.dark.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
