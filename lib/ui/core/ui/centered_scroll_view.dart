import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows [child] in the middle and scrolls when there is too little height.
class CenteredScrollView extends StatelessWidget {
  const CenteredScrollView({
    super.key,
    this.padding = const EdgeInsets.all(24),
    this.maxWidth = 480,
    required this.child,
  });

  final EdgeInsets padding;
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: _SteadyCenter(
            child: Padding(
              padding: padding,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centres its child, but keeps the top in place when only the child's height
/// changes. Otherwise a message that appears while typing would move the
/// field.
class _SteadyCenter extends SingleChildRenderObjectWidget {
  const _SteadyCenter({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSteadyCenter();
}

class _RenderSteadyCenter extends RenderShiftedBox {
  _RenderSteadyCenter() : super(null);

  BoxConstraints? _centeredFor;
  double _top = 0;

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(
      Size(constraints.maxWidth, child.size.height),
    );
    final free = size.height - child.size.height;
    if (_centeredFor != constraints) {
      _centeredFor = constraints;
      _top = free / 2;
    }
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      math.min(_top, free),
    );
  }
}
