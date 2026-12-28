import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';
import '../../themes/fonts.dart';
import '../../themes/ios_theme.dart';

/// The Secret Key with buttons to copy it and to save the Emergency Kit.
class SecretKeyCardIos extends StatelessWidget {
  const SecretKeyCardIos({
    super.key,
    required this.secretKey,
    required this.isCaptured,
    required this.copied,
    this.error,
    this.onRetry,
    required this.onCopy,
    required this.onSavePdf,
  });

  /// Null while it may not be shown.
  final String? secretKey;

  /// Whether the screen is being recorded or mirrored.
  final bool isCaptured;

  /// Whether the copy button tells that it worked.
  final bool copied;

  /// Why the Secret Key can't be read. Offers [onRetry].
  final Exception? error;
  final VoidCallback? onRetry;

  /// Null while there is nothing to copy.
  final VoidCallback? onCopy;

  /// Null while there is nothing to save or it is being saved.
  final VoidCallback? onSavePdf;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final error = this.error;

    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.emergencyKitSecretKey,
            style: text.footnote.copyWith(color: secondary),
          ),
          const SizedBox(height: 12),
          switch ((secretKey, error)) {
            (final secretKey?, _) => Text(
              secretKey,
              style: text.textStyle.copyWith(
                fontFamily: VosskenFonts.mono,
                fontWeight: FontWeight.w500,
                fontSize: 18,
                height: 26 / 18,
              ),
            ),
            (_, final error?) => Text(
              errorText(l10n, error),
              style: text.subheadline.copyWith(
                color: CupertinoColors.systemRed.resolveFrom(context),
              ),
            ),
            _ when isCaptured => Text(
              l10n.emergencyKitHidden,
              style: text.subheadline.copyWith(color: secondary),
            ),
            _ => const CupertinoActivityIndicator(),
          },
          const SizedBox(height: 12),
          if (error != null)
            CupertinoButton.tinted(
              sizeStyle: CupertinoButtonSize.small,
              onPressed: onRetry,
              child: Text(l10n.retryAction),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SmallButton(
                  onPressed: onCopy,
                  icon: copied
                      ? CupertinoIcons.checkmark
                      : CupertinoIcons.doc_on_doc,
                  label: copied
                      ? l10n.emergencyKitCopied
                      : l10n.emergencyKitCopy,
                ),
                _SmallButton(
                  onPressed: onSavePdf,
                  icon: CupertinoIcons.doc_richtext,
                  label: l10n.emergencyKitSavePdf,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton.tinted(
      sizeStyle: CupertinoButtonSize.small,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      minimumSize: const Size(44, 40),
      borderRadius: BorderRadius.circular(8),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(icon, size: 18),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
