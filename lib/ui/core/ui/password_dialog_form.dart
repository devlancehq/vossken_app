import 'package:flutter/widgets.dart';

/// What a dialog that asks for the master password shows and does. Each
/// platform has a dialog that draws it.
abstract interface class PasswordDialogForm {
  String get title;
  String get text;

  /// Label of the button that submits.
  String get action;

  FocusNode get focus;
  bool get obscured;
  void toggleObscured();
  void setPassword(String value);

  /// Shown at the field.
  String? get error;

  bool get isBusy;

  /// Null while there is no password or it is being checked.
  VoidCallback? get submit;

  /// For the keyboard's button, which would close the keyboard otherwise.
  void submitFromKeyboard();

  /// Null while the password is being checked.
  VoidCallback? get cancel;
}
