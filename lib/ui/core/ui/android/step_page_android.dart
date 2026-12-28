import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// One step of a task, with its main action at the bottom.
class StepPageAndroid extends StatelessWidget {
  const StepPageAndroid({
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
    void close() => unawaited(Navigator.of(context).maybePop());
    return Scaffold(
      appBar: AppBar(
        leading: isStart
            ? CloseButton(onPressed: close)
            : BackButton(onPressed: close),
        title: Text(title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: children,
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}
