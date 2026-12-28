import 'package:vossken_app/data/repositories/screen_protection/screen_protection_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

class ScreenProtectionRepositoryFake extends ScreenProtectionRepository {
  /// Screens that hold the protection now.
  int holders = 0;
  bool failProtect = false;
  bool failAppWide = false;
  bool _isCaptured = false;

  @override
  bool get isCaptured => _isCaptured;

  set isCaptured(bool value) {
    _isCaptured = value;
    notifyListeners();
  }

  @override
  bool get isProtecting => holders > 0;

  @override
  bool isAppWide = false;

  @override
  bool isAppWideFixed = false;

  @override
  Future<Result<void>> start() async => const Result.ok(null);

  @override
  Future<Result<void>> protect() async {
    if (failProtect) {
      return const Result.error(AppException(AppError.screenProtectionFailed));
    }
    holders++;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> release() async {
    holders--;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> setAppWide({required bool enabled}) async {
    if (failAppWide) {
      return const Result.error(AppException(AppError.screenProtectionFailed));
    }
    isAppWide = enabled;
    return const Result.ok(null);
  }
}
