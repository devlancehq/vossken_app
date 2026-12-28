import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import 'bottom_bar_ios.dart';
import 'sheet_header_ios.dart';

/// One step of a task, with its main action at the bottom.
class StepPageIos extends StatelessWidget {
  const StepPageIos({
    super.key,
    required this.title,
    this.isStart = false,
    this.bottom,
    required this.children,
  });

  final String title;

  /// Closes the whole page instead of going a step back.
  final bool isStart;
  final Widget? bottom;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void close() => unawaited(Navigator.of(context).maybePop());
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        padding: EdgeInsetsDirectional.zero,
        leading: isStart
            ? BarTextButtonIos(label: l10n.cancelAction, onPressed: close)
            : CupertinoNavigationBarBackButton(
                previousPageTitle: l10n.backAction,
                onPressed: close,
              ),
        middle: Text(title),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: children,
                ),
              ),
            ),
          ),
          if (bottom != null) BottomBarIos(child: bottom!),
        ],
      ),
    );
  }
}
