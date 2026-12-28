import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_view.dart';
import 'generator_controls_android.dart';

class GeneratorScreenAndroid extends StatelessWidget {
  const GeneratorScreenAndroid({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.generatorTitle)),
    body: GeneratorView(
      viewModel: viewModel,
      onError: showErrorAndroid,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: GeneratorControlsAndroid(viewModel: viewModel, gap: 16),
      ),
    ),
  );
}
