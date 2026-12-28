import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/step_page_android.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/server_pin_viewmodel.dart';
import '../server_pin_form.dart';
import '../sync_setup_form.dart';
import 'sync_steps_android.dart';

class ServerPinScreenAndroid extends StatelessWidget {
  const ServerPinScreenAndroid({super.key, required this.viewModel});

  final ServerPinViewModel viewModel;

  @override
  Widget build(BuildContext context) => ServerPinForm(
    viewModel: viewModel,
    onDone: (context) => Navigator.of(context).pop(true),
    onError: showErrorAndroid,
    builder: (context, form) {
      final l10n = context.l10n;
      return StepPageAndroid(
        title: l10n.serverPinTitle,
        bottom: BottomButtonAndroid(
          label: l10n.serverPinSaveAction,
          isBusy: form.isBusy,
          onPressed: form.submit,
        ),
        children: [
          SyncLeadAndroid(l10n.serverPinLead),
          GroupedList(
            children: [
              ListTile(
                leading: const GroupedListIcon(Icons.key_outlined),
                title: Text(l10n.serverPinCurrent),
                subtitle: Text(viewModel.currentPin),
              ),
            ],
          ),
          TextField(
            key: const ValueKey('pin'),
            controller: form.pin,
            focusNode: form.focus,
            scrollPadding: syncFieldScrollPadding,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: viewModel.setPin,
            onSubmitted: (_) => form.submit?.call(),
            decoration: syncDecorationAndroid(
              label: l10n.serverPinTitle,
              icon: Icons.key_outlined,
              help: l10n.serverPinHelp,
              error: form.error,
            ),
          ),
          InfoCard(
            message: l10n.serverPinNote,
            tone: InfoCardTone.warning,
            style: AndroidTheme.infoCardStyle(context),
          ),
        ],
      );
    },
  );
}
