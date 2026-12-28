import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../themes/desktop_theme.dart';

bool get _isMac => defaultTargetPlatform == TargetPlatform.macOS;

/// [key] with Command on macOS and with Control elsewhere.
SingleActivator commandShortcut(LogicalKeyboardKey key) =>
    SingleActivator(key, meta: _isMac, control: !_isMac);

/// The keys of [commandShortcut] as text.
String commandShortcutLabel(String key) => _isMac ? '⌘$key' : 'Ctrl+$key';

/// The keys that do the same as the button this is in.
class ShortcutHintDesktop extends StatelessWidget {
  const ShortcutHintDesktop(this.label, {super.key}) : _onPrimary = false;

  /// For a button in the brand colour.
  const ShortcutHintDesktop.onPrimary(this.label, {super.key})
    : _onPrimary = true;

  final String label;
  final bool _onPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Text(
        label,
        style: DesktopTheme.captionStyle(
          context,
        ).copyWith(color: _onPrimary ? colors.primaryForeground : null),
      ),
    );
  }
}

/// A key in a small frame.
class KeyDesktop extends StatelessWidget {
  const KeyDesktop(String this._label, {super.key}) : _icon = null;
  const KeyDesktop.icon(IconData this._icon, {super.key}) : _label = null;

  final String? _label;
  final IconData? _icon;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final label = _label;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(4),
        ),
        child: label == null
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Icon(_icon, size: 12, color: colors.mutedForeground),
              )
            : Text(label, style: DesktopTheme.captionStyle(context)),
      ),
    );
  }
}
