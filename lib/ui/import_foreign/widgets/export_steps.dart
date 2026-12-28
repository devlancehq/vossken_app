import 'package:flutter/foundation.dart';

import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../l10n/l10n.dart';
import 'import_foreign_text.dart';

typedef ExportStep = ({String title, String text});

/// How an app's passwords get here.
enum ExportWay {
  file,

  /// The other app sends them and opens this one.
  sent,
  sentOrFile,

  /// This app asks for them, and the system shows who can send them.
  requested,

  /// Only another app can export them on this system version.
  otherApp,
}

ExportWay exportWayFor(ForeignApp app, {required bool canReceive}) =>
    switch ((app, defaultTargetPlatform)) {
      (ForeignApp.apple, TargetPlatform.iOS) =>
        canReceive ? ExportWay.sent : ExportWay.otherApp,
      (ForeignApp.apple, TargetPlatform.macOS) when canReceive =>
        ExportWay.sentOrFile,
      (ForeignApp.google, TargetPlatform.android) when canReceive =>
        ExportWay.requested,
      _ => ExportWay.file,
    };

/// How [app] sends its passwords without a file.
List<ExportStep> directStepsFor(AppLocalizations l10n, ForeignApp app) =>
    switch (defaultTargetPlatform) {
      TargetPlatform.android => [
        (
          title: l10n.foreignImportStepContinue,
          text: l10n.foreignImportStepContinueText,
        ),
        (
          title: l10n.foreignImportStepChooseApp(app.label(l10n)),
          text: l10n.foreignImportStepChooseAppText,
        ),
        (
          title: l10n.foreignImportStepCheck,
          text: l10n.foreignImportStepCheckText,
        ),
      ],
      TargetPlatform.iOS => [
        (
          title: l10n.foreignImportStepStart,
          text: l10n.foreignImportStepStartIos,
        ),
        (
          title: l10n.foreignImportStepSelect,
          text: l10n.foreignImportStepSelectText,
        ),
        (
          title: l10n.foreignImportStepChooseVossken,
          text: l10n.foreignImportStepChooseVosskenText,
        ),
      ],
      _ => [
        (
          title: l10n.foreignImportStepStart,
          text: l10n.foreignImportStepStartMac,
        ),
        (
          title: l10n.foreignImportStepChooseVossken,
          text: l10n.foreignImportStepSelectText,
        ),
        (
          title: l10n.foreignImportStepUnlock,
          text: l10n.foreignImportStepUnlockText,
        ),
      ],
    };

/// How to get a file out of [app] and onto this device.
List<ExportStep> exportStepsFor(
  AppLocalizations l10n,
  ForeignApp app, {
  required bool canReceive,
}) {
  final isAndroid = defaultTargetPlatform == TargetPlatform.android;
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  final isPhone = isAndroid || isIos;

  if (app == ForeignApp.safari) {
    return [
      if (isAndroid)
        (
          title: l10n.foreignImportStepOpenOnApple,
          text: l10n.foreignImportPathSafariAndroid,
        )
      else
        (
          title: l10n.foreignImportStepOpen,
          text: isIos
              ? l10n.foreignImportPathSafariIos
              : l10n.foreignImportPathSafari,
        ),
      (
        title: l10n.foreignImportStepContents,
        text: l10n.foreignImportStepContentsText,
      ),
      if (isAndroid)
        (
          title: l10n.foreignImportStepMove,
          text: l10n.foreignImportStepMoveZip,
        )
      else
        (
          title: l10n.foreignImportStepSave,
          text: isIos
              ? l10n.foreignImportStepSaveZip
              : l10n.foreignImportStepSaveZipMac,
        ),
    ];
  }
  if (app == ForeignApp.apple && isAndroid) {
    return [
      (
        title: l10n.foreignImportStepOpenOnMac,
        text: l10n.foreignImportPathAppleMac,
      ),
      (
        title: l10n.foreignImportStepOpenOnWindows,
        text: l10n.foreignImportPathAppleWindows,
      ),
      (
        title: l10n.foreignImportStepMove,
        text: l10n.foreignImportStepMoveText,
      ),
    ];
  }
  if (app == ForeignApp.apple) {
    return [
      if (canReceive)
        (
          title: l10n.foreignImportStepFile,
          text: l10n.foreignImportStepFileText,
        )
      else ...[
        (title: l10n.foreignImportStepOpen, text: l10n.foreignImportPathApple),
        (
          title: l10n.foreignImportStepSave,
          text: l10n.foreignImportStepSaveCsv,
        ),
        (
          title: l10n.foreignImportStepChooseFile,
          text: l10n.foreignImportStepChooseFileText,
        ),
      ],
    ];
  }

  // Null where the app only exports on a computer.
  final phonePath = switch (app) {
    ForeignApp.chrome when isAndroid => l10n.foreignImportPathChromeAndroid,
    ForeignApp.google when isAndroid => l10n.foreignImportPathGoogleAndroid,
    ForeignApp.brave when isAndroid => l10n.foreignImportPathBraveAndroid,
    ForeignApp.bitwarden => l10n.foreignImportPathBitwardenPhone,
    ForeignApp.generic => l10n.foreignImportPathCsv,
    _ => null,
  };
  final computerPath = switch (app) {
    ForeignApp.brave => l10n.foreignImportPathBrave,
    ForeignApp.chrome => l10n.foreignImportPathChrome,
    ForeignApp.edge => l10n.foreignImportPathEdge,
    ForeignApp.firefox => l10n.foreignImportPathFirefox,
    ForeignApp.safari => l10n.foreignImportPathSafari,
    ForeignApp.apple => l10n.foreignImportPathApple,
    ForeignApp.bitwarden => l10n.foreignImportPathBitwarden,
    ForeignApp.google => l10n.foreignImportPathGoogle,
    ForeignApp.generic => l10n.foreignImportPathCsv,
  };
  final needsComputer = isPhone && phonePath == null;

  return [
    (
      title: needsComputer
          ? l10n.foreignImportStepOpenOnComputer
          : l10n.foreignImportStepOpen,
      text: isPhone ? phonePath ?? computerPath : computerPath,
    ),
    if (app == ForeignApp.bitwarden)
      (
        title: isPhone
            ? l10n.foreignImportStepEncryptedPhone
            : l10n.foreignImportStepEncrypted,
        text: l10n.foreignImportStepEncryptedText,
      ),
    if (app == ForeignApp.generic)
      (
        title: l10n.foreignImportStepHeader,
        text: l10n.foreignImportStepHeaderText,
      ),
    if (needsComputer)
      (title: l10n.foreignImportStepMove, text: l10n.foreignImportStepMoveText)
    else
      (
        title: l10n.foreignImportStepSave,
        text: l10n.foreignImportStepSaveText,
      ),
  ];
}
