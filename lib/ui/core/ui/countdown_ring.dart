import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';

/// Ring that empties until a 2FA code changes.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.period,
    required this.seconds,
    required this.size,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
    this.textStyle,
  });

  /// How long each code is valid, in seconds.
  final int period;

  /// Until the code changes.
  final int seconds;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  /// Shows the seconds inside the ring.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final textStyle = this.textStyle;
    return Semantics(
      label: context.l10n.secondsLeft(seconds),
      excludeSemantics: true,
      child: CustomPaint(
        painter: _RingPainter(
          progress: seconds / period,
          strokeWidth: strokeWidth,
          color: color,
          trackColor: trackColor,
        ),
        child: SizedBox.square(
          dimension: size,
          child: textStyle == null
              ? null
              : Padding(
                  padding: EdgeInsets.all(strokeWidth + 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('$seconds', style: textStyle),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Rebuilds every second with the seconds until a 2FA code changes.
class CountdownBuilder extends StatefulWidget {
  const CountdownBuilder({
    super.key,
    required this.period,
    required this.builder,
  });

  /// How long each code is valid, in seconds.
  final int period;
  final Widget Function(BuildContext context, int seconds) builder;

  @override
  State<CountdownBuilder> createState() => _CountdownBuilderState();
}

class _CountdownBuilderState extends State<CountdownBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = clock.now().millisecondsSinceEpoch ~/ 1000;
    return widget.builder(context, widget.period - now % widget.period);
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(rect, paint..color = trackColor)
      ..drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      strokeWidth != oldDelegate.strokeWidth ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor;
}
