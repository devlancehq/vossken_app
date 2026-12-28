import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/field_kind.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../field_text.dart';
import 'passkey_info_dialog_desktop.dart';

/// A passkey can't be typed in, so that kind only explains where it comes from.
/// [systemWithoutPasskeys] is the system's version if it is too old for them.
Future<FieldKind?> showFieldKindDialogDesktop(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) async {
  final kind = await showDialogDesktop<FieldKind>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => const FieldKindDialogDesktop(),
  );
  if (kind != FieldKind.passkey) return kind;
  if (context.mounted) {
    await showPasskeyInfoDialogDesktop(
      context,
      systemWithoutPasskeys: systemWithoutPasskeys,
    );
  }
  return null;
}

class FieldKindDialogDesktop extends StatelessWidget {
  const FieldKindDialogDesktop({super.key});

  /// Fits four tiles in a row, with the dialog's padding and border.
  static const _width = 610.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      constraints: const BoxConstraints(maxWidth: _width),
      title: Text(l10n.addFieldTitleDesktop),
      description: Text(l10n.addFieldTextDesktop),
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _Kinds(title: l10n.addFieldVisible, kinds: visibleKinds),
          _Kinds(
            title: l10n.addFieldHidden,
            kinds: const [...hiddenKinds, FieldKind.passkey],
          ),
        ],
      ),
    );
  }
}

class _Kinds extends StatelessWidget {
  const _Kinds({required this.title, required this.kinds});

  final String title;
  final List<FieldKind> kinds;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: DesktopTheme.captionStyle(
              context,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final kind in kinds) _KindTile(kind)],
        ),
      ],
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile(this.kind);

  final FieldKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadButton.outline(
      // The border adds 1 pixel on each side.
      width: 132,
      height: 46 + MediaQuery.textScalerOf(context).scale(24),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      expands: true,
      decoration: const ShadDecoration(
        border: ShadBorder(radius: BorderRadius.all(Radius.circular(8))),
      ),
      onPressed: () => Navigator.of(context).pop(kind),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(kind.icon.desktop, size: 20),
          Text(
            kind.titleDesktop(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
