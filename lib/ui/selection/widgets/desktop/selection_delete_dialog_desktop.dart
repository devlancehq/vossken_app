import 'package:flutter/widgets.dart';

import '../../../../domain/models/folder/selection_counts.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/delete_confirmation_desktop.dart';
import '../selection_text.dart';

/// Returns true if everything that is selected can be deleted.
Future<bool?> showSelectionDeleteDialogDesktop(
  BuildContext context,
  SelectionCounts counts,
  int selected,
) {
  final l10n = context.l10n;
  return showDeleteConfirmationDesktop(
    context,
    title: counts.title(l10n, selected),
    lines: counts.lines(l10n),
    text: counts.textDesktop(l10n),
    action: counts.action(l10n),
  );
}
