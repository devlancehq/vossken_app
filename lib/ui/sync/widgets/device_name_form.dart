import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/models/sync/sync_device.dart';

/// What the dialogs for this device's name have in common. Closes its route
/// with the new name. [builder] draws the platform's look.
class DeviceNameForm extends StatefulWidget {
  const DeviceNameForm({super.key, required this.name, required this.builder});

  /// The name so far. Empty if it has none.
  final String name;
  final Widget Function(BuildContext context, DeviceNameFormState form)
  builder;

  @override
  State<DeviceNameForm> createState() => DeviceNameFormState();
}

class DeviceNameFormState extends State<DeviceNameForm> {
  // Typing replaces the old name.
  late final name = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.name,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.name.length,
      ),
    ),
  );

  final focus = FocusNode();

  final formatters = [LengthLimitingTextInputFormatter(maxDeviceNameLength)];

  /// Null while there is no name.
  VoidCallback? get submit => name.text.trim().isEmpty
      ? null
      : () => Navigator.of(context).pop(name.text.trim());

  /// For the keyboard's button, which would close the keyboard otherwise.
  void submitFromKeyboard() => submit?.call();

  void cancel() => Navigator.of(context).pop();

  @override
  void dispose() {
    name.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: name,
    builder: (context, _) => widget.builder(context, this),
  );
}
