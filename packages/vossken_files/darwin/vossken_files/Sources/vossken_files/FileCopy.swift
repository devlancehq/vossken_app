import Foundation

/// Why a copy failed; `code` is the Pigeon error code sent to Dart.
public enum FileCopyError: Error, Equatable {
  case tooLarge
  case failed

  public var code: String {
    switch self {
    case .tooLarge: return "tooLarge"
    case .failed: return "failed"
    }
  }
}

/// Streamed file copies (Foundation only, unit-tested in `darwin/tests`). Nothing here logs.
public enum FileCopy {
  /// Name of the private copy of a picked file; the picked file's own name is never used.
  public static let pickedName = "picked-backup"

  private static let bufferSize = 64 * 1024

  /// Streams [source] into [target] (created or truncated). More than [maxBytes] →
  /// `.tooLarge`. On any failure [target] is removed, so nothing half-written stays behind.
  public static func copy(from source: URL, to target: URL, maxBytes: Int64) throws {
    do {
      try stream(from: source, to: target, maxBytes: maxBytes)
    } catch {
      try? FileManager.default.removeItem(at: target)
      throw (error as? FileCopyError) ?? .failed
    }
  }

  /// Copies a picked file into [directory] (must exist) as [pickedName] → the copy's URL.
  public static func copyIn(from source: URL, directory: URL, maxBytes: Int64) throws -> URL {
    var isDirectory: ObjCBool = false
    guard maxBytes > 0,
      FileManager.default.fileExists(atPath: directory.path, isDirectory: &isDirectory),
      isDirectory.boolValue
    else { throw FileCopyError.failed }
    let target = directory.appendingPathComponent(pickedName, isDirectory: false)
    try copy(from: source, to: target, maxBytes: maxBytes)
    return target
  }

  /// A file name without any path: the last component, never "", "." or "..".
  public static func safeName(_ name: String, fallback: String = "backup") -> String {
    let last = (name as NSString).lastPathComponent
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: ":", with: "_")
    return ["", ".", ".."].contains(last) ? fallback : last
  }

  private static func stream(from source: URL, to target: URL, maxBytes: Int64) throws {
    guard let input = InputStream(url: source), let output = OutputStream(url: target, append: false)
    else { throw FileCopyError.failed }
    input.open()
    output.open()
    defer {
      input.close()
      output.close()
    }
    if input.streamStatus == .error || output.streamStatus == .error { throw FileCopyError.failed }
    var buffer = [UInt8](repeating: 0, count: bufferSize)
    var total: Int64 = 0
    while true {
      let read = input.read(&buffer, maxLength: buffer.count)
      if read < 0 { throw FileCopyError.failed }
      if read == 0 { return }
      total += Int64(read)
      if total > maxBytes { throw FileCopyError.tooLarge }
      var offset = 0
      while offset < read {
        let written = buffer.withUnsafeBufferPointer {
          output.write($0.baseAddress! + offset, maxLength: read - offset)
        }
        if written <= 0 { throw FileCopyError.failed }
        offset += written
      }
    }
  }
}
