import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../view_models/licenses_viewmodel.dart';
import '../license_text.dart';

class LicensesScreenIos extends StatelessWidget {
  const LicensesScreenIos({super.key, required this.viewModel});

  final LicensesViewModel viewModel;

  void _open(BuildContext context, String package) => unawaited(
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (context) => _PackageScreen(
          package: package,
          viewModel: viewModel,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemBackground,
      navigationBar: CupertinoNavigationBar(
        // The tabs would fight over one shared transition.
        transitionBetweenRoutes: false,
        leading: CupertinoNavigationBarBackButton(
          previousPageTitle: l10n.settingsTitle,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(l10n.settingsLicensesTitleIos),
      ),
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => !viewModel.loaded
            ? const Center(child: CupertinoActivityIndicator())
            : SafeArea(
                bottom: false,
                child: ListView.separated(
                  padding: EdgeInsets.only(bottom: 16 + padding.bottom),
                  itemCount: viewModel.packages.length,
                  separatorBuilder: (context, _) => Container(
                    height: 1 / MediaQuery.devicePixelRatioOf(context),
                    margin: const EdgeInsetsDirectional.only(start: 16),
                    color: CupertinoColors.separator.resolveFrom(context),
                  ),
                  itemBuilder: (context, index) {
                    final package = viewModel.packages[index];
                    return CupertinoListTile(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      title: Text(package),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _open(context, package),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class _PackageScreen extends StatelessWidget {
  const _PackageScreen({required this.package, required this.viewModel});

  final String package;
  final LicensesViewModel viewModel;

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: CupertinoColors.systemBackground,
    navigationBar: CupertinoNavigationBar(
      transitionBetweenRoutes: false,
      leading: CupertinoNavigationBarBackButton(
        previousPageTitle: context.l10n.settingsLicensesTitleIos,
        onPressed: () => Navigator.of(context).pop(),
      ),
      middle: Text(package),
    ),
    child: SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          LicenseText(
            licenses: viewModel.licensesOf(package),
            style: CupertinoTheme.of(context).textTheme.footnote,
            dividerColor: CupertinoColors.separator.resolveFrom(context),
          ),
        ],
      ),
    ),
  );
}
