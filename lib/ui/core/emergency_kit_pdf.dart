import '../../domain/models/emergency_kit/emergency_kit_document.dart';
import '../../l10n/l10n.dart';

/// The localized PDF for a Secret Key, and the name to save it under.
typedef EmergencyKitPdf = ({
  EmergencyKitDocument Function(String secretKey) document,
  String fileName,
});

EmergencyKitPdf emergencyKitPdf(AppLocalizations l10n) => (
  fileName: l10n.emergencyKitFileName,
  document: (secretKey) => EmergencyKitDocument(
    title: l10n.emergencyKitPdfTitle,
    created: l10n.emergencyKitPdfCreated(DateTime.now()),
    lead: l10n.emergencyKitPdfLead,
    secretKeyLabel: l10n.emergencyKitSecretKey,
    secretKey: secretKey,
    notes: [
      l10n.emergencyKitPdfNoteStore,
      l10n.emergencyKitPdfNotePassword,
      l10n.emergencyKitPdfNoteReset,
    ],
  ),
);
