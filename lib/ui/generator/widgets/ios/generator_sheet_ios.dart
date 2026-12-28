import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_provider.dart';
import '../generator_text.dart';
import '../generator_view.dart';
import 'generator_controls_ios.dart';

/// Ends with the password to use, or null.
Future<String?> showGeneratorSheetIos(BuildContext context) {
  return showCupertinoModalPopup<String>(
    context: context,
    builder: (context) => GeneratorProvider(
      builder: (context, viewModel) => GeneratorSheetIos(viewModel: viewModel),
    ),
  );
}

class GeneratorSheetIos extends StatelessWidget {
  const GeneratorSheetIos({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GeneratorView(
      viewModel: viewModel,
      onError: showErrorIos,
      builder: (context) => ModalSheetIos(
        isTall: true,
        header: SheetHeaderIos(
          leading: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: () => Navigator.of(context).pop(),
            child: Icon(CupertinoIcons.back, semanticLabel: l10n.backAction),
          ),
          title: l10n.fieldGenerateAction,
        ),
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ActionButtonIos(
            label: viewModel.mode.useAction(l10n),
            onPressed: viewModel.password == null
                ? null
                : () => Navigator.of(context).pop(viewModel.password),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: GeneratorControlsIos(viewModel: viewModel),
        ),
      ),
    );
  }
}
