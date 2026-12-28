import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/scan/scan_repository.dart';
import 'package:vossken_app/domain/models/scan/scan_prompt.dart';
import 'package:vossken_app/utils/result.dart';

class ScanRepositoryFake extends Fake implements ScanRepository {
  /// What the camera finds. Null if the user closes the scanner.
  Result<String?> scanned = const Result.ok(null);

  /// What is found on the screen or in an image. Null if the user picks none.
  Result<List<String>?> found = const Result.ok(null);

  final prompts = <ScanPrompt>[];
  int screens = 0;
  int images = 0;

  @override
  Future<Result<String?>> scan(ScanPrompt prompt) async {
    prompts.add(prompt);
    return scanned;
  }

  @override
  Future<Result<List<String>?>> scanScreen() async {
    screens++;
    return found;
  }

  @override
  Future<Result<List<String>?>> scanImage() async {
    images++;
    return found;
  }
}
