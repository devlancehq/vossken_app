import 'package:material_ui/material_ui.dart';

import 'grouped_list_android.dart';

/// [GroupedList] with its title above.
class TitledListAndroid extends StatelessWidget {
  const TitledListAndroid({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GroupedListHeader(title),
      GroupedList(children: children),
    ],
  );
}
