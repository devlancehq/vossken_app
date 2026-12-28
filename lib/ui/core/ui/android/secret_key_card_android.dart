import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';
import '../../themes/fonts.dart';

/// The Secret Key with buttons to copy it and to save the Emergency Kit.
class SecretKeyCardAndroid extends StatelessWidget {
  const SecretKeyCardAndroid({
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;
    final error = this.error;

    return Card.filled(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        // The buttons reserve 4 more pixels above and below for taps.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.emergencyKitSecretKey,
              style: text.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            switch ((secretKey, error)) {
              (final secretKey?, _) => Text(
                secretKey,
                style: text.titleMedium?.copyWith(
                  fontFamily: VosskenFonts.mono,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  height: 26 / 18,
                ),
              ),
              (_, final error?) => Text(
                errorText(l10n, error),
                style: text.bodyMedium?.copyWith(color: colors.error),
              ),
              _ when isCaptured => Text(
                l10n.emergencyKitHidden,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              _ => const LinearProgressIndicator(),
            },
            const SizedBox(height: 8),
            if (error != null)
              FilledButton.tonal(
                onPressed: onRetry,
                child: Text(l10n.retryAction),
              )
            else
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onCopy,
                      icon: Icon(
                        copied ? Icons.check : Icons.copy_outlined,
                      ),
                      label: Text(
                        copied
                            ? l10n.emergencyKitCopied
                            : l10n.emergencyKitCopy,
                      ),
                    ),
                  ),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onSavePdf,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(l10n.emergencyKitSavePdf),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
