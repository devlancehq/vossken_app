import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoColors, CupertinoPageScaffold;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:shadcn_ui/shadcn_ui.dart' show ShadTheme;

import '../../../utils/result.dart';
import '../../core/ui/retry_view.dart';
import '../view_models/start_viewmodel.dart';

/// Empty while the app starts. If that fails, says why and offers another
/// try.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key, required this.viewModel});

  final StartViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final start = viewModel.start;
    final content = ListenableBuilder(
      listenable: start,
      builder: (context, _) => switch (start.result) {
        Error(:final error) => SafeArea(
          child: RetryView(error: error, onRetry: start.execute),
        ),
        _ => const SizedBox.expand(),
      },
    );
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        child: content,
      ),
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows => ColoredBox(
        color: ShadTheme.of(context).colorScheme.background,
        child: content,
      ),
      _ => Scaffold(body: content),
    };
  }
}
