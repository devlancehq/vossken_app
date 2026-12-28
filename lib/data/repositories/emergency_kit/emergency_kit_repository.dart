import '../../../domain/models/emergency_kit/emergency_kit_document.dart';
import '../../../utils/result.dart';

abstract class EmergencyKitRepository {
  /// Lets the user save [document] as a PDF. False if they cancelled. No
  /// copy stays in the app.
  Future<Result<bool>> savePdf(
    EmergencyKitDocument document, {
    required String suggestedName,
  });

  /// Deletes what [savePdf] left if the app was killed while it ran. Call
  /// this when the app starts.
  Future<Result<void>> deleteLeftovers();
}
