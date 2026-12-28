import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../view_models/generator_viewmodel.dart';

/// Keeps a generator while the page or sheet built by [builder] is open.
class GeneratorProvider extends StatelessWidget {
  const GeneratorProvider({super.key, required this.builder});

  final Widget Function(BuildContext context, GeneratorViewModel viewModel)
  builder;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => GeneratorViewModel(
      generatorRepository: context.read(),
      settingsRepository: context.read(),
      clipboardRepository: context.read(),
      screenProtectionRepository: context.read(),
    ),
    builder: (context, _) => builder(context, context.read()),
  );
}
