import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../field_text.dart';

/// Tells how a passkey gets into the vault, or that the system is too old.
Future<void> showPasskeyInfoSheetIos(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) => showModalSheetIos<void>(
  context: context,
  header: Builder(
    builder: (context) => SheetHeaderIos(
      leading: const SizedBox.shrink(),
      title: context.l10n.fieldPasskey,
      trailing: BarTextButtonIos.main(
        label: context.l10n.doneAction,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
  ),
  builder: (context) => _Steps(systemWithoutPasskeys),
);

class _Steps extends StatelessWidget {
  const _Steps(this.systemWithoutPasskeys);

  final String? systemWithoutPasskeys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = CupertinoTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            l10n.passkeyInfoText,
            textAlign: TextAlign.center,
            style: theme.textTheme.subheadline.copyWith(
              color: IosTheme.supportingText.resolveFrom(context),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              spacing: 16,
              children: [
                if (systemWithoutPasskeys case final version?)
                  _Row(
                    leading: Icon(
                      CupertinoIcons.info_circle,
                      color: theme.primaryColor,
                    ),
                    title: l10n.passkeysUnsupported,
                    text: l10n.passkeysUnsupportedTextIos(version),
                  )
                else
                  for (final (index, (title, text)) in passkeySteps(
                    l10n,
                  ).indexed)
                    _Row(
                      leading: Text(
                        '${index + 1}',
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.footnote.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      isCircled: true,
                      title: title,
                      text: text,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    this.isCircled = false,
    required this.title,
    required this.text,
  });

  final Widget leading;
  final bool isCircled;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    return Row(
      spacing: 12,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: isCircled
              ? BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                )
              : null,
          child: leading,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: theme.textTheme.navTitleTextStyle),
              Text(
                text,
                style: theme.textTheme.subheadline.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
