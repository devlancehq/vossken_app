import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/field_kind.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../field_text.dart';
import 'passkey_info_sheet_ios.dart';

/// Returns the kind of the new field. A passkey can't be added by hand, so
/// that choice only leads to an explanation.
/// [systemWithoutPasskeys] is the system's version if it is too old for them.
Future<FieldKind?> showFieldKindSheetIos(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) async {
  final kind = await showModalSheetIos<FieldKind>(
    context: context,
    header: Builder(
      builder: (context) => SheetHeaderIos(
        leading: BarTextButtonIos(
          label: context.l10n.cancelAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: context.l10n.addFieldAction,
      ),
    ),
    builder: (context) => const FieldKindSheetIos(),
  );
  if (kind != FieldKind.passkey) return kind;
  if (context.mounted) {
    await showPasskeyInfoSheetIos(
      context,
      systemWithoutPasskeys: systemWithoutPasskeys,
    );
  }
  return null;
}

class FieldKindSheetIos extends StatelessWidget {
  const FieldKindSheetIos({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.addFieldText,
            textAlign: TextAlign.center,
            style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 28),
          _KindSection(title: l10n.addFieldBasic, kinds: visibleKinds),
          const SizedBox(height: 20),
          _KindSection(
            title: l10n.addFieldHidden,
            help: l10n.addFieldHiddenHelp,
            kinds: const [...hiddenKinds, FieldKind.passkey],
          ),
        ],
      ),
    );
  }
}

class _KindSection extends StatelessWidget {
  const _KindSection({required this.title, this.help, required this.kinds});

  final String title;
  final String? help;
  final List<FieldKind> kinds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final help = this.help;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            header: true,
            child: SectionCaptionIos(title.toUpperCase()),
          ),
        ),
        if (help != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SectionCaptionIos(
              help,
              icon: CupertinoIcons.eye_slash,
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          additionalDividerMargin: IconListTileIos.additionalDividerMargin,
          children: [
            for (final kind in kinds)
              IconListTileIos(
                icon: kind.icon.ios,
                title: kind.title(l10n),
                subtitle: kind.details(l10n),
                showChevron: false,
                onTap: () => Navigator.of(context).pop(kind),
              ),
          ],
        ),
      ],
    );
  }
}
