import 'package:material_ui/material_ui.dart';

/// The progress or the result of a task. There is no way back.
class TaskPageAndroid extends StatelessWidget {
  const TaskPageAndroid({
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
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(title, style: theme.textTheme.headlineSmall),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}
