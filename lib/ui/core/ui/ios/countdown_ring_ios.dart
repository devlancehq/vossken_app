import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';
import '../countdown_ring.dart';

/// Ring with the seconds until a 2FA code changes.
class CountdownRingIos extends StatelessWidget {
  const CountdownRingIos({
    super.key,
    required this.period,
    required this.seconds,
  });

  final int period;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    return CountdownRing(
      period: period,
      seconds: seconds,
      size: 32,
      strokeWidth: 3,
      color: theme.primaryColor,
      trackColor: CupertinoColors.systemFill.resolveFrom(context),
      textStyle: theme.textTheme.footnote.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
