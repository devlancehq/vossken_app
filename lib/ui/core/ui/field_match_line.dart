import 'package:flutter/widgets.dart';

import '../../../domain/models/item/search_result.dart';
import '../../../l10n/l10n.dart';
import 'icon_line.dart';

/// Which field of a found item matched, as a line of its row in a list.
class FieldMatchLine extends StatelessWidget {
  const FieldMatchLine({
    super.key,
    required this.match,
    required this.icon,
    required this.hiddenIcon,
    required this.style,
  });

  final FieldMatch match;
  final IconData icon;

  /// For a field whose value is hidden, so that only its name matched.
  final IconData hiddenIcon;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => IconLine(
    icon: match.hidden && match.text == null ? hiddenIcon : icon,
    text: [
      if (match.label.isNotEmpty) context.l10n.searchMatchedField(match.label),
      ?match.text,
    ].join(' · '),
    style: style,
  );
}
