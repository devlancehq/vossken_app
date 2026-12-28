import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../open_vault.dart';

Future<void> showOpenVaultSheetIos(BuildContext context) {
  return showModalSheetIos<void>(
    context: context,
    builder: (context) => const OpenVaultSheetIos(),
  );
}

class OpenVaultSheetIos extends StatelessWidget {
  const OpenVaultSheetIos({super.key});

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(CupertinoLocalizations.of(context).cancelButtonLabel),
          ),
        ),
        Text(
          l10n.openVaultTitle,
          textAlign: TextAlign.center,
          style: text.title3,
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            l10n.openVaultSubtitle,
            textAlign: TextAlign.center,
            style: text.subheadline.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
        ),
        const SizedBox(height: 16),
        CupertinoListSection.insetGrouped(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          additionalDividerMargin: IconListTileIos.additionalDividerMargin,
          children: [
            IconListTileIos(
              icon: CupertinoIcons.device_laptop,
              title: l10n.openVaultJoinTitle,
              subtitle: l10n.openVaultJoinSubtitle,
              onTap: () => openVaultWith(context, Routes.joinVault),
            ),
            IconListTileIos(
              icon: CupertinoIcons.doc_text,
              title: l10n.openVaultRestoreTitle,
              subtitle: l10n.openVaultRestoreSubtitle,
              onTap: () => openVaultWith(context, Routes.restoreVault),
            ),
          ],
        ),
      ],
    );
  }
}
