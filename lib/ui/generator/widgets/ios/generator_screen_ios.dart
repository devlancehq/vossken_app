import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_view.dart';
import 'generator_controls_ios.dart';

class GeneratorScreenIos extends StatelessWidget {
  const GeneratorScreenIos({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: CupertinoColors.systemGroupedBackground,
    child: CustomScrollView(
      slivers: [
        CupertinoSliverNavigationBar(
          largeTitle: Text(context.l10n.generatorTitle),
          // The tabs would fight over one shared transition.
          transitionBetweenRoutes: false,
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            sliver: SliverToBoxAdapter(
              child: GeneratorView(
                viewModel: viewModel,
                onError: showErrorIos,
                builder: (context) =>
                    GeneratorControlsIos(viewModel: viewModel),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
