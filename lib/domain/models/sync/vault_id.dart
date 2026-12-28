/// The vault ID in [text], or null if there is none. It may be typed in groups
/// and in capitals.
String? parseVaultId(String text) {
  final id = text.replaceAll(RegExp(r'[\s-]'), '').toLowerCase();
  return RegExp(r'^[0-9a-f]{32}$').hasMatch(id) ? id : null;
}
