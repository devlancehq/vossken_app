import 'package:intl/intl.dart';

/// Stands for a hidden value. Doesn't tell how long the value is.
const maskedValue = '••••••••••••';

/// Stands for a hidden 2FA code.
const maskedCode = '••• •••';

/// A 2FA code in two halves, such as 481 093.
String formatCode(String code) {
  final half = code.length ~/ 2;
  return code.length < 6
      ? code
      : '${code.substring(0, half)} ${code.substring(half)}';
}

/// [value] as a readable date. Any other text stays as it is.
String formatDate(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? value : formatDay(date);
}

String formatDay(DateTime time) => DateFormat.yMMMd().format(time);
