import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show FilledButton, Theme;
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadTheme;

import '../../../l10n/l10n.dart';
import '../error_text.dart';
import '../themes/android_theme.dart';
import '../themes/ios_theme.dart';
import 'centered_scroll_view.dart';
import 'ios/action_button_ios.dart';
import 'vossken_logo.dart';

/// Takes the place of a screen's content when it couldn't be loaded.
class RetryView extends StatelessWidget {
  const RetryView({super.key, required this.error, required this.onRetry});

  final Exception error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final retry = l10n.retryAction;
    final TextStyle titleStyle;
    final TextStyle textStyle;
    final Widget button;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        final text = CupertinoTheme.of(context).textTheme;
        titleStyle = text.title2;
        textStyle = text.textStyle;
        button = ActionButtonIos(label: retry, onPressed: onRetry);
      case TargetPlatform.macOS ||
          TargetPlatform.linux ||
          TargetPlatform.windows:
        final text = ShadTheme.of(context).textTheme;
        titleStyle = text.h3;
        textStyle = text.p;
        button = ShadButton(onPressed: onRetry, child: Text(retry));
      case TargetPlatform.android || TargetPlatform.fuchsia:
        final text = Theme.of(context).textTheme;
        titleStyle = text.headlineSmall!;
        textStyle = text.bodyLarge!;
        button = FilledButton(
          style: AndroidTheme.largeButton(context),
          onPressed: onRetry,
          child: Text(retry),
        );
    }

    return CenteredScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const Center(child: VosskenLogo(height: 72)),
          Text(
            l10n.errorTitle,
            style: titleStyle,
            textAlign: TextAlign.center,
          ),
          Text(
            errorText(l10n, error),
            style: textStyle,
            textAlign: TextAlign.center,
          ),
          button,
        ],
      ),
    );
  }
}
