import '../../domain/models/item/item_field.dart';
import '../../l10n/l10n.dart';

extension PasskeyText on ItemField {
  /// What deleting this passkey means.
  String deleteText(AppLocalizations l10n) => mayProtectData
      ? l10n.passkeyDeleteKeyText(website)
      : l10n.passkeyDeleteText(website);
}
