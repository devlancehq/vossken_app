import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/option_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../view_models/settings_viewmodel.dart';
import '../settings_view.dart';

/// A page to pick the value of one setting.
class ChoiceScreenIos<T extends Object> extends StatelessWidget {
  const ChoiceScreenIos({
    super.key,
    required this.viewModel,
    required this.title,
    required this.lead,
    this.header,
    this.note,
    required this.values,
    required this.current,
    required this.label,
    required this.onChanged,
  });

  final SettingsViewModel viewModel;
  final String title;

  /// What the user picks here.
  final String lead;
  final String? header;
  final String? note;
  final List<T> values;
  final T Function() current;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final supporting = IosTheme.supportingText.resolveFrom(context);
    final header = this.header;
    final note = this.note;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        // The tabs would fight over one shared transition.
        transitionBetweenRoutes: false,
        leading: CupertinoNavigationBarBackButton(
          previousPageTitle: context.l10n.settingsTitle,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(title),
      ),
      child: SettingsView(
        viewModel: viewModel,
        onError: showErrorIos,
        builder: (context) => SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.only(
              top: 12,
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  lead,
                  style: text.subheadline.copyWith(color: supporting),
                ),
              ),
              CupertinoListSection.insetGrouped(
                // A header brings its own space.
                margin: EdgeInsets.fromLTRB(
                  16,
                  header == null ? 16 : 0,
                  16,
                  8,
                ),
                dividerMargin: 16,
                additionalDividerMargin: 0,
                header: header == null
                    ? null
                    : Semantics(
                        container: true,
                        header: true,
                        child: SectionCaptionIos(header.toUpperCase()),
                      ),
                footer: note == null
                    ? null
                    : Semantics(
                        container: true,
                        child: SectionCaptionIos(
                          note,
                          icon: CupertinoIcons.info_circle,
                          color: supporting,
                        ),
                      ),
                children: [
                  for (final value in values)
                    OptionTileIos(
                      label: label(value),
                      selected: value == current(),
                      onTap: () => onChanged(value),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
