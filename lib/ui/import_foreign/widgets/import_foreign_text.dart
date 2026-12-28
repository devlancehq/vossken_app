import '../../../domain/models/import_foreign/column_choice.dart';
import '../../../domain/models/import_foreign/column_kind.dart';
import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../l10n/l10n.dart';
import '../view_models/import_foreign_viewmodel.dart';

const foreignBrowsers = [
  ForeignApp.brave,
  ForeignApp.chrome,
  ForeignApp.edge,
  ForeignApp.firefox,
  ForeignApp.safari,
];

const foreignPasswordManagers = [
  ForeignApp.apple,
  ForeignApp.bitwarden,
  ForeignApp.google,
];

extension ForeignAppText on ForeignApp {
  String label(AppLocalizations l10n) => switch (this) {
    ForeignApp.brave => 'Brave',
    ForeignApp.chrome => 'Chrome',
    ForeignApp.edge => 'Edge',
    ForeignApp.firefox => 'Firefox',
    ForeignApp.safari => 'Safari',
    ForeignApp.apple => 'Apple Passwords',
    ForeignApp.bitwarden => 'Bitwarden',
    ForeignApp.google => 'Google Password Manager',
    ForeignApp.generic => l10n.foreignImportCsv,
  };
}

extension ColumnKindText on ColumnKind {
  String label(AppLocalizations l10n) => switch (this) {
    ColumnKind.name => l10n.foreignImportKindName,
    ColumnKind.url => l10n.fieldUrlDesktop,
    ColumnKind.username => l10n.fieldUsername,
    ColumnKind.email => l10n.fieldEmail,
    ColumnKind.password => l10n.fieldPassword,
    ColumnKind.totp => l10n.fieldTotp,
    ColumnKind.note => l10n.fieldNote,
    ColumnKind.text => l10n.fieldText,
    ColumnKind.skip => l10n.foreignImportKindSkip,
  };

  /// Null if the column isn't imported.
  ItemIcon? get icon => switch (this) {
    ColumnKind.name => ItemIcon.label,
    ColumnKind.url => ItemIcon.url,
    ColumnKind.username => ItemIcon.username,
    ColumnKind.email => ItemIcon.email,
    ColumnKind.password => ItemIcon.password,
    ColumnKind.totp => ItemIcon.totp,
    ColumnKind.note => ItemIcon.note,
    ColumnKind.text => ItemIcon.text,
    ColumnKind.skip => null,
  };
}

extension ColumnChoiceText on ColumnChoice {
  String label(AppLocalizations l10n) => switch (kind) {
    ColumnKind.password || ColumnKind.totp => l10n.foreignImportAlwaysHidden(
      kind.label(l10n),
    ),
    _ => kind.label(l10n),
  };
}

extension ForeignCountText on ForeignCount {
  String label(AppLocalizations l10n) => switch (this) {
    ForeignCount.logins => l10n.foreignImportLogins,
    ForeignCount.cards => l10n.foreignImportCards,
    ForeignCount.notes => l10n.foreignImportNotes,
    ForeignCount.keys => l10n.foreignImportKeys,
    ForeignCount.folders => l10n.foreignImportFolders,
    ForeignCount.passkeys => l10n.foreignImportPasskeys,
    ForeignCount.attachments => l10n.foreignImportAttachments,
    ForeignCount.identities => l10n.foreignImportIdentities,
    ForeignCount.other => l10n.foreignImportOtherEntries,
    ForeignCount.badRows => l10n.foreignImportBadRows,
    ForeignCount.added => l10n.foreignImportAdded,
    ForeignCount.foldersAdded => l10n.foreignImportFoldersAdded,
    ForeignCount.notImported => l10n.foreignImportNotImported,
    ForeignCount.passkeysLeft => l10n.foreignImportPasskeysLeft,
    ForeignCount.attachmentsLeft => l10n.foreignImportAttachmentsLeft,
  };
}
