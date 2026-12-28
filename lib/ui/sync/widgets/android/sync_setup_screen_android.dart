import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/step_page_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../view_models/sync_setup_viewmodel.dart';
import '../sync_setup_form.dart';
import '../sync_text.dart';
import 'sync_steps_android.dart';

class SyncSetupScreenAndroid extends StatelessWidget {
  const SyncSetupScreenAndroid({super.key, required this.viewModel});

  final SyncSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => SyncSetupForm(
    viewModel: viewModel,
    onDone: (context) => context.pop(true),
    onError: showErrorAndroid,
    builder: (context, form) => switch (form.viewModel.step) {
      SyncSetupStep.server => SyncServerStepAndroid(form, isStart: true),
      SyncSetupStep.checked => SyncCheckedStepAndroid(form),
      SyncSetupStep.confirm => _Confirm(form),
    },
  );
}

class _Confirm extends StatelessWidget {
  const _Confirm(this.form);

  final SyncSetupFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    return StepPageAndroid(
      title: l10n.syncSetupTitle,
      bottom: BottomButtonAndroid(
        label: l10n.syncSetupAction,
        isBusy: viewModel.finish.running,
        onPressed: form.finish,
      ),
      children: [
        if (form.finishError case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FieldErrorAndroid(error),
          ),
        GroupedList(
          children: [
            SyncServerTileAndroid(viewModel),
            ListTile(
              leading: const GroupedListIcon(Icons.visibility_outlined),
              title: Text(l10n.syncSetupSees),
              subtitle: Text(l10n.syncSetupSeesText),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(_showServerSees(context)),
            ),
          ],
        ),
        SyncPasswordFieldAndroid(
          form,
          help: l10n.syncSetupPasswordHelp,
          onNext: form.deviceNameFocus.requestFocus,
        ),
        SyncDeviceNameFieldAndroid(form),
      ],
    );
  }
}

Future<void> _showServerSees(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        final l10n = context.l10n;
        List<Widget> rows(List<String> texts, IconData icon) => [
          for (final text in texts)
            ListTile(
              minTileHeight: 56,
              leading: Icon(icon, color: theme.colorScheme.primary),
              title: Text(text),
            ),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.syncSetupSees,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Text(
                    l10n.syncSetupSeesLead,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TitledListAndroid(
                  title: l10n.syncSetupCanSee,
                  children: rows(
                    serverSees(l10n),
                    Icons.visibility_outlined,
                  ),
                ),
                TitledListAndroid(
                  title: l10n.syncSetupNeverSees,
                  children: rows(
                    serverNeverSees(l10n),
                    Icons.visibility_off_outlined,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
