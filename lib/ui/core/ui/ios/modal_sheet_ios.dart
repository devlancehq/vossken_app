import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Shows [builder]'s content in a [ModalSheetIos].
Future<T?> showModalSheetIos<T>({
  required BuildContext context,
  Widget? header,
  required WidgetBuilder builder,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (context) => ModalSheetIos(
      header: header,
      child: Builder(builder: builder),
    ),
  );
}

/// Sheet as tall as its content, like a UIKit sheet at its medium detent,
/// with a grabber. Dragging it down far or fast enough closes it. Stays
/// between the status bar and the keyboard.
class ModalSheetIos extends StatefulWidget {
  const ModalSheetIos({
    super.key,
    this.header,
    this.footer,
    this.isTall = false,
    required this.child,
  });

  /// Stays in place while [child] scrolls.
  final Widget? header;

  /// Stays in place below [child].
  final Widget? footer;

  /// Takes all the height, so that it stays the same when [child] changes.
  final bool isTall;

  final Widget child;

  @override
  State<ModalSheetIos> createState() => _ModalSheetIosState();
}

class _ModalSheetIosState extends State<ModalSheetIos>
    with SingleTickerProviderStateMixin {
  late final _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  )..addListener(() => setState(() {}));
  double _drag = 0;
  double _settleFrom = 0;

  double get _offset =>
      _settle.isAnimating ? _settleFrom * (1 - _settle.value) : _drag;

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _settle.stop();
    setState(() => _drag = math.max(0, _drag + details.delta.dy));
  }

  void _onDragEnd(DragEndDetails details) {
    final height = context.size?.height ?? double.infinity;
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (velocity > 700 || _drag > height / 3) {
      Navigator.of(context).pop();
      return;
    }
    _settleFrom = _drag;
    _drag = 0;
    _settle.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(
        top: media.viewPadding.top + 8,
        bottom: media.viewInsets.bottom,
      ),
      child: GestureDetector(
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: Transform.translate(
          offset: Offset(0, _offset),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: ColoredBox(
              color: CupertinoColors.systemGroupedBackground.resolveFrom(
                context,
              ),
              child: DefaultTextStyle(
                style: theme.textTheme.textStyle,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(top: 5, bottom: 10),
                          width: 36,
                          height: 5,
                          decoration: BoxDecoration(
                            color: CupertinoColors.tertiaryLabel.resolveFrom(
                              context,
                            ),
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                      ),
                      ?widget.header,
                      Flexible(
                        fit: widget.isTall ? FlexFit.tight : FlexFit.loose,
                        child: SingleChildScrollView(
                          // Lets short content pass vertical drags to the
                          // sheet.
                          physics: const ClampingScrollPhysics(),
                          child: widget.child,
                        ),
                      ),
                      ?widget.footer,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
