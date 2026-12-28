import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Slider for whole numbers. Clicking or dragging anywhere on it moves it
/// there.
class SliderDesktop extends StatefulWidget {
  const SliderDesktop({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.label,
    required this.formatValue,
    required this.onChanged,
  });

  final int min;
  final int max;
  final int value;

  /// Read by screen readers.
  final String label;
  final String Function(int value) formatValue;
  final ValueChanged<int> onChanged;

  @override
  State<SliderDesktop> createState() => _SliderDesktopState();
}

class _SliderDesktopState extends State<SliderDesktop> {
  late final _controller = ShadSliderController(
    initialValue: widget.value.toDouble(),
  );

  @override
  void didUpdateWidget(SliderDesktop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.value = widget.value.toDouble();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _moveTo(double x, double width) {
    final part = (x / width).clamp(0.0, 1.0);
    final value = widget.min + (part * (widget.max - widget.min)).round();
    if (value != widget.value) widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          // ShadSlider misplaces the mouse in a nested navigator that doesn't
          // start at the left of the window, so it only gets the keyboard.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (details) => _moveTo(details.localPosition.dx, width),
            onHorizontalDragUpdate: (details) =>
                _moveTo(details.localPosition.dx, width),
            child: SizedBox(
              height: 20,
              child: Center(
                child: IgnorePointer(
                  // Hides the marks of the steps, which are too many.
                  child: ShadTheme(
                    data: theme.copyWith(
                      colorScheme: theme.colorScheme.copyWith(
                        border: const Color(0x00000000),
                      ),
                    ),
                    child: ShadSlider(
                      controller: _controller,
                      min: widget.min.toDouble(),
                      max: widget.max.toDouble(),
                      divisions: widget.max - widget.min,
                      label: widget.label,
                      semanticFormatterCallback: (value) =>
                          widget.formatValue(value.round()),
                      onChanged: (value) => widget.onChanged(value.round()),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
