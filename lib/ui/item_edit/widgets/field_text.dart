import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../l10n/l10n.dart';
import '../../core/field_values.dart';
import '../view_models/item_edit_viewmodel.dart';
import '../view_models/totp_setup_viewmodel.dart';
import '../view_models/wallet_words_viewmodel.dart';

/// The kinds whose values are visible unless the user hides them.
const visibleKinds = [
  FieldKind.text,
  FieldKind.username,
  FieldKind.email,
  FieldKind.phone,
  FieldKind.url,
  FieldKind.date,
  FieldKind.note,
];

const hiddenKinds = [
  FieldKind.password,
  FieldKind.pin,
  FieldKind.key,
  FieldKind.walletWords,
  FieldKind.totp,
];

/// How a passkey gets into the vault: a title and a text for each step.
List<(String, String)> passkeySteps(AppLocalizations l10n) => [
  (l10n.passkeyInfoOpen, l10n.passkeyInfoOpenText),
  (
    l10n.passkeyInfoChoose,
    switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS => l10n.passkeyInfoChooseText,
      _ => l10n.passkeyInfoChooseTextDesktop,
    },
  ),
  (l10n.passkeyInfoCheck, l10n.passkeyInfoCheckText),
];

extension FieldKindText on FieldKind {
  ItemIcon get icon => ItemIcon.forKinds([this]);

  String title(AppLocalizations l10n) => switch (this) {
    FieldKind.text => l10n.fieldText,
    FieldKind.username => l10n.fieldUsername,
    FieldKind.email => l10n.fieldEmail,
    FieldKind.phone => l10n.fieldPhone,
    FieldKind.url => l10n.fieldUrl,
    FieldKind.date => l10n.fieldDate,
    FieldKind.note => l10n.fieldNote,
    FieldKind.password => l10n.fieldPassword,
    FieldKind.pin => l10n.fieldPin,
    FieldKind.key => l10n.fieldKey,
    FieldKind.walletWords => l10n.fieldWalletWords,
    FieldKind.totp => l10n.fieldTotp,
    FieldKind.passkey => l10n.fieldPasskey,
    _ => '',
  };

  String titleDesktop(AppLocalizations l10n) =>
      this == FieldKind.url ? l10n.fieldUrlDesktop : title(l10n);

  /// What a field of this kind holds.
  String details(AppLocalizations l10n) => switch (this) {
    FieldKind.text => l10n.fieldTextDetails,
    FieldKind.username => l10n.fieldUsernameDetails,
    FieldKind.email => l10n.fieldEmailDetails,
    FieldKind.phone => l10n.fieldPhoneDetails,
    FieldKind.url => l10n.fieldUrlDetails,
    FieldKind.date => l10n.fieldDateDetails,
    FieldKind.note => l10n.fieldNoteDetails,
    FieldKind.password => l10n.fieldPasswordDetails,
    FieldKind.pin => l10n.fieldPinDetails,
    FieldKind.key => l10n.fieldKeyDetails,
    FieldKind.walletWords => l10n.fieldWalletWordsDetails,
    FieldKind.totp => l10n.fieldTotpDetails,
    FieldKind.passkey => l10n.fieldPasskeyDetails,
    _ => '',
  };

  /// The kind's name inside a sentence.
  String inText(AppLocalizations l10n) => l10n.fieldKindInText(name);

  TextInputType get keyboard => switch (this) {
    FieldKind.email => TextInputType.emailAddress,
    FieldKind.phone => TextInputType.phone,
    FieldKind.url => TextInputType.url,
    FieldKind.note => TextInputType.multiline,
    FieldKind.pin => TextInputType.number,
    FieldKind.password ||
    FieldKind.key ||
    FieldKind.walletWords ||
    FieldKind.totp => TextInputType.visiblePassword,
    _ => TextInputType.text,
  };

  TextCapitalization get capitalization => switch (this) {
    FieldKind.text || FieldKind.note => TextCapitalization.sentences,
    _ => TextCapitalization.none,
  };

  /// Suggestions and corrections only help with normal text.
  bool get isProse => this == FieldKind.text || this == FieldKind.note;

  List<TextInputFormatter> get formatters => [
    if (this == FieldKind.pin) FilteringTextInputFormatter.digitsOnly,
  ];
}

extension FieldDraftText on FieldDraft {
  bool get isMasked => kind.isAlwaysHidden || hidden;

  /// What stands for a hidden value.
  String get mask => kind == FieldKind.totp ? maskedCode : maskedValue;

  /// How long each 2FA code is valid. Null for other fields.
  int? get codePeriod => switch (value) {
    TotpValue(:final period) => period,
    final OtpAuthValue link => link.period,
    _ => null,
  };

  /// What a list of fields shows, or null for a hidden value.
  String? get visibleText => switch (value) {
    TextValue(:final text) when !isMasked =>
      kind == FieldKind.date ? formatDate(text) : text,
    KeyValue(:final fileName) when fileName.isNotEmpty => fileName,
    _ => null,
  };
}

extension EditedFieldText on EditedField {
  /// What a list of fields shows above the value.
  String get listLabel {
    if (draft.kind != FieldKind.walletWords) return draft.label;
    final count = switch (draft.value) {
      TextValue(:final text) => text.split(' ').length,
      _ => wordCount,
    };
    return count == null ? draft.label : '${draft.label} · $count';
  }
}

/// Such as 411 bytes or 1.2 KB.
String formatSize(AppLocalizations l10n, int bytes) => bytes < 1024
    ? l10n.sizeBytes(bytes)
    : l10n.sizeKilobytes(NumberFormat('0.#').format(bytes / 1024));

/// The text below the paste button.
String walletWordsPasteText(
  AppLocalizations l10n,
  WalletWordsViewModel words,
) => switch (words.pasteError) {
  WalletWordsPasteError.noWords => l10n.walletWordsNothingToPaste,
  WalletWordsPasteError.tooMany => l10n.walletWordsTooMany(
    WalletWordsViewModel.maxCount,
  ),
  null => switch (words.pastedCount) {
    null => l10n.walletWordsPasteHelp,
    final count => l10n.walletWordsPasted(count),
  },
};

String walletWordsLengthText(
  AppLocalizations l10n,
  WalletWordsLength length,
) => switch (length) {
  WalletWordsLength.twelve => l10n.walletWordsCount(12),
  WalletWordsLength.twentyFour => l10n.walletWordsCount(24),
  WalletWordsLength.other => l10n.walletWordsOther,
};

/// The text below the words. Names the first word that can't be right.
({String text, bool isWarning}) walletWordsHelp(
  AppLocalizations l10n,
  WalletWordsViewModel words, {
  required String correctHelp,
}) {
  for (var index = 0; index < words.count; index++) {
    if (words.isUnknown(index)) {
      return (text: l10n.walletWordsUnknown(index + 1), isWarning: true);
    }
  }
  final text = words.length == WalletWordsLength.other
      ? l10n.walletWordsOtherHelp
      : words.isComplete
      ? correctHelp
      : l10n.walletWordsTypeHelp;
  return (text: text, isWarning: false);
}

/// Why a key can't be used, for the text below its field.
String keyErrorText(AppLocalizations l10n, AppError error) => switch (error) {
  AppError.fileTooLarge => l10n.fieldKeyTooLarge,
  AppError.fileEmpty => l10n.fieldKeyFileEmpty,
  AppError.filePickerUnavailable => l10n.errorFilePicker,
  _ => l10n.fieldKeyFileFailed,
};

/// Why there is no code from the setup key, for the text below its field.
String? totpErrorText(AppLocalizations l10n, TotpSetupViewModel totp) =>
    switch (totp.scanError) {
      null => totp.showsWrongKey ? l10n.totpKeyWrong : null,
      AppError.scanCameraDenied => l10n.scanCameraDenied,
      AppError.scanUnavailable => l10n.scanUnavailable,
      AppError.scanScreenUnavailable => l10n.scanScreenUnavailable,
      AppError.scanNothingFound => l10n.scanNothingFound,
      AppError.scanNotTotpCode ||
      AppError.scanTooLarge => l10n.scanNotTotpCode,
      _ => l10n.scanFailed,
    };

/// How a date is saved, such as 2027-03-31.
String dateValue(DateTime date) => DateFormat('yyyy-MM-dd', 'en').format(date);
