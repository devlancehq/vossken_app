import 'package:material_ui/material_ui.dart';

import '../countdown_ring.dart';

/// Ring with the seconds until a 2FA code changes.
class CountdownRingAndroid extends StatelessWidget {
  const CountdownRingAndroid({
    super.key,
    required this.period,
    required this.seconds,
  });

  final int period;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CountdownRing(
      period: period,
      seconds: seconds,
      size: 32,
      strokeWidth: 3,
      color: theme.colorScheme.primary,
      trackColor: theme.colorScheme.primaryContainer,
      textStyle: theme.textTheme.labelMedium,
    );
  }
}
