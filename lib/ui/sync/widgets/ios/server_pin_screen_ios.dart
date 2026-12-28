import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/step_page_ios.dart';
import '../../../core/ui/ios/text_field_ios.dart';
import '../../view_models/server_pin_viewmodel.dart';
import '../server_pin_form.dart';
import '../sync_setup_form.dart';
import 'sync_steps_ios.dart';

class ServerPinScreenIos extends StatelessWidget {
  const ServerPinScreenIos({super.key, required this.viewModel});

  final ServerPinViewModel viewModel;

  @override
  Widget build(BuildContext context) => ServerPinForm(
    viewModel: viewModel,
    onDone: (context) => Navigator.of(context).pop(true),
    onError: showErrorIos,
    builder: (context, form) {
      final l10n = context.l10n;
      return StepPageIos(
        title: l10n.serverPinTitle,
        bottom: ActionButtonIos(
          label: l10n.serverPinSaveAction,
          busy: form.isBusy,
          onPressed: form.submit,
        ),
        children: [
          SyncLeadIos(l10n.serverPinLead),
          CupertinoListSection.insetGrouped(
            margin: EdgeInsets.zero,
            topMargin: 0,
            children: [
              IconListTileIos(
                icon: CupertinoIcons.lock_shield,
                title: l10n.serverPinCurrent,
                subtitle: viewModel.currentPin,
              ),
            ],
          ),
          SyncFieldIos(
            key: const ValueKey('pin'),
            label: l10n.serverPinTitle,
            help: l10n.serverPinHelp,
            error: form.error,
            child: TextFieldIos(
              label: l10n.serverPinTitle,
              icon: CupertinoIcons.lock_shield,
              controller: form.pin,
              focusNode: form.focus,
              scrollPadding: syncFieldScrollPadding,
              isProse: false,
              textInputAction: TextInputAction.done,
              onChanged: viewModel.setPin,
              onEditingComplete: () {
                form.focus.unfocus();
                form.submit?.call();
              },
            ),
          ),
          InfoCard(
            message: l10n.serverPinNote,
            tone: InfoCardTone.warning,
            style: IosTheme.infoCardStyle(context),
          ),
        ],
      );
    },
  );
}
