import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/option_tile_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';

/// Asks what happens to the copy on the server. Returns whether to delete it,
/// or null to leave sync on.
Future<bool?> showSyncTurnOffSheetIos(BuildContext context) =>
    showModalSheetIos<bool>(
      context: context,
      header: SheetHeaderIos(
        leading: Builder(
          builder: (context) => BarTextButtonIos(
            label: context.l10n.cancelAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: context.l10n.syncTurnOffTitle,
      ),
      builder: (context) => const _Options(),
    );

class _Options extends StatefulWidget {
  const _Options();

  @override
  State<_Options> createState() => _OptionsState();
}

class _OptionsState extends State<_Options> {
  bool _deletes = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            l10n.syncTurnOffText,
            style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
          CupertinoListSection.insetGrouped(
            margin: EdgeInsets.zero,
            topMargin: 0,
            additionalDividerMargin: 0,
            children: [
              OptionTileIos(
                label: l10n.syncTurnOffKeep,
                details: l10n.syncTurnOffKeepText,
                selected: !_deletes,
                onTap: () => setState(() => _deletes = false),
              ),
              OptionTileIos(
                label: l10n.syncTurnOffDelete,
                details: l10n.syncTurnOffDeleteText,
                selected: _deletes,
                onTap: () => setState(() => _deletes = true),
              ),
            ],
          ),
          ActionButtonIos(
            label: _deletes ? l10n.syncTurnOffDeleteAction : l10n.syncTurnOff,
            isDestructive: _deletes,
            onPressed: () => Navigator.of(context).pop(_deletes),
          ),
        ],
      ),
    );
  }
}
