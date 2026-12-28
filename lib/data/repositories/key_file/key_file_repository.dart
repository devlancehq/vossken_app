import '../../../domain/models/item/field_value.dart';
import '../../../utils/result.dart';

/// Keys the user takes from a file or saves as one.
abstract class KeyFileRepository {
  /// Lets the user pick a file and returns it as a key with the file's name,
  /// or null if they cancelled. No copy stays behind.
  Future<Result<KeyValue?>> pick();

  /// Lets the user save [key] as a file with the same bytes as the one it came
  /// from. False if they cancelled. No other copy stays behind.
  Future<Result<bool>> save(KeyValue key);

  /// Deletes what a killed app left behind. Call once at app start.
  Future<Result<void>> deleteLeftovers();
}
