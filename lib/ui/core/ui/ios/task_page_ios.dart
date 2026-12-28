import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';
import 'bottom_bar_ios.dart';

/// The progress or the result of a task. There is no way back.
class TaskPageIos extends StatelessWidget {
  const TaskPageIos({
    super.key,
    required this.title,
    required this.text,
    this.bottom,
    required this.children,
  });

  final String title;
  final String text;
  final Widget? bottom;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context).textTheme;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            title,
                            style: theme.title2.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          text,
                          style: theme.subheadline.copyWith(
                            color: IosTheme.supportingText.resolveFrom(
                              context,
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...children,
                  ],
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
