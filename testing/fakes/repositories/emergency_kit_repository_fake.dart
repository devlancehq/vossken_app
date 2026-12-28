import 'package:vossken_app/data/repositories/emergency_kit/emergency_kit_repository.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';
import 'package:vossken_app/utils/result.dart';

class EmergencyKitRepositoryFake implements EmergencyKitRepository {
  EmergencyKitRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;
  Result<bool> saveResult = const Result.ok(true);
  EmergencyKitDocument? saved;
  String? savedName;

  @override
  Future<Result<bool>> savePdf(
    EmergencyKitDocument document, {
    required String suggestedName,
  }) async {
    saved = document;
    savedName = suggestedName;
    return saveResult;
  }

  @override
  Future<Result<void>> deleteLeftovers() async {
    log.add('deleteKits');
    return const Result.ok(null);
  }
}
