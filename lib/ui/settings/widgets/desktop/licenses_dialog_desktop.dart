import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/selectable_row_desktop.dart';
import '../../view_models/licenses_viewmodel.dart';
import '../license_text.dart';

Future<void> showLicensesDialogDesktop(BuildContext context) =>
    showDialogDesktop<void>(
      context: context,
      barrierLabel: context.l10n.closeAction,
      builder: (context) => ChangeNotifierProvider(
        create: (_) => LicensesViewModel(),
        builder: (context, _) => _LicensesDialog(viewModel: context.read()),
      ),
    );

/// The packages next to the licenses of the open one.
class _LicensesDialog extends StatelessWidget {
  const _LicensesDialog({required this.viewModel});

  final LicensesViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final l10n = context.l10n;
    final height = (MediaQuery.sizeOf(context).height - 260).clamp(
      160.0,
      460.0,
    );
    return ShadDialog(
      constraints: const BoxConstraints(maxWidth: 760),
      title: Text(l10n.settingsLicenses),
      closeIcon: const SizedBox.shrink(),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeAction),
        ),
      ],
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final open = viewModel.openPackage;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 220,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: viewModel.packages.length,
                    itemBuilder: (context, index) {
                      final package = viewModel.packages[index];
                      return SelectableRowDesktop(
                        selected: package == open,
                        onPressed: () => viewModel.open(package),
                        child: Text(
                          package,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
                Container(width: 1, color: colors.border),
                Expanded(
                  child: open == null
                      ? const SizedBox.shrink()
                      : SingleChildScrollView(
                          // Another package starts at the top.
                          key: ValueKey(open),
                          padding: const EdgeInsets.all(16),
                          child: LicenseText(
                            licenses: viewModel.licensesOf(open),
                            style: DesktopTheme.captionStyle(context),
                            dividerColor: colors.border,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
