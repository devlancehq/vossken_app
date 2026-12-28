import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';
import '../../themes/desktop_theme.dart';
import '../../themes/fonts.dart';

/// The Secret Key with buttons to copy it and to save the Emergency Kit.
class SecretKeyCardDesktop extends StatelessWidget {
  const SecretKeyCardDesktop({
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
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final error = this.error;

    return ShadCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Text(
            l10n.emergencyKitSecretKey,
            style: DesktopTheme.captionStyle(context),
          ),
          switch ((secretKey, error)) {
            (final secretKey?, _) => Text(
              secretKey,
              style: TextStyle(
                fontFamily: VosskenFonts.mono,
                fontWeight: FontWeight.w500,
                fontSize: 18,
                height: 24 / 18,
                color: colors.foreground,
              ),
            ),
            (_, final error?) => Text(
              errorText(l10n, error),
              style: theme.textTheme.muted.copyWith(color: colors.destructive),
            ),
            _ when isCaptured => Text(
              l10n.emergencyKitHidden,
              style: theme.textTheme.muted,
            ),
            _ => const ShadProgress(minHeight: 4),
          },
          if (error != null)
            ShadButton.outline(
              onPressed: onRetry,
              child: Text(l10n.retryAction),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ShadButton.outline(
                  enabled: onCopy != null,
                  onPressed: onCopy,
                  leading: Icon(
                    copied ? LucideIcons.check : LucideIcons.copy,
                    size: 16,
                  ),
                  child: Text(
                    copied ? l10n.emergencyKitCopied : l10n.emergencyKitCopy,
                  ),
                ),
                ShadButton.outline(
                  enabled: onSavePdf != null,
                  onPressed: onSavePdf,
                  leading: const Icon(LucideIcons.fileDown, size: 16),
                  child: Flexible(
                    child: Text(
                      l10n.emergencyKitSavePdf,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
