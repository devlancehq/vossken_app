import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The licenses of one package under each other.
class LicenseText extends StatelessWidget {
  const LicenseText({
    super.key,
    required this.licenses,
    required this.style,
    required this.dividerColor,
  });

  final List<List<LicenseParagraph>> licenses;
  final TextStyle style;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final (index, license) in licenses.indexed) ...[
        if (index > 0) Container(height: 1, color: dividerColor),
        for (final paragraph in license)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: paragraph.indent > 0 ? 16.0 * paragraph.indent : 0,
            ),
            child: Text(
              paragraph.text,
              style: style,
              textAlign: paragraph.indent == LicenseParagraph.centeredIndent
                  ? TextAlign.center
                  : TextAlign.start,
            ),
          ),
      ],
    ],
  );
}
