import Foundation

/// The only text a scan may hand back (Foundation only, unit-tested on macOS by
/// `swift test --package-path packages/vossken_scan/darwin/tests`).
enum ScanFilter {
  /// Longest text handed back, in UTF-8 bytes; the Dart side checks the same limit again.
  static let maxBytes = 2048

  enum Outcome: Equatable {
    case text(String)
    case tooLarge
  }

  /// A decoded QR text → handed back as is, or refused when it is longer than [maxBytes].
  static func check(_ text: String) -> Outcome {
    text.utf8.count <= maxBytes ? .text(text) : .tooLarge
  }
}
