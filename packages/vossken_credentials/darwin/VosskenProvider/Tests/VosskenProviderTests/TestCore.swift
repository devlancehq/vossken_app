import CryptoKit
import XCTest

@testable import VosskenProvider

enum TestCore {
  /// `VOSSKEN_CORE_DIR`, or the release files of a checkout next to the app's.
  static func library() throws -> URL {
    let folder =
      ProcessInfo.processInfo.environment["VOSSKEN_CORE_DIR"].map { URL(fileURLWithPath: $0) }
      ?? (0..<8).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        .appendingPathComponent("vossken_core/dist")
    #if arch(arm64)
      let file = folder.appendingPathComponent("libvossken-macos-arm64.dylib")
    #else
      let file = folder.appendingPathComponent("libvossken-macos-x86_64.dylib")
    #endif
    guard FileManager.default.fileExists(atPath: file.path) else {
      throw XCTSkip("Set VOSSKEN_CORE_DIR to the folder with the core's release files")
    }
    return file
  }

  /// Returns the new vault's Secret Key.
  static func createVault(at file: URL, password: String, items: [String] = []) throws -> Data {
    typealias Text = UnsafeMutablePointer<CChar>
    typealias Create = @convention(c) (Text?, UnsafeMutablePointer<UInt8>?, Int) -> Text?
    typealias Add = @convention(c) (Int64, UnsafeMutablePointer<UInt8>?, Int) -> Text?
    typealias Close = @convention(c) (Int64) -> Text?
    let library = dlopen(try library().path, RTLD_NOW)
    let create = unsafeBitCast(dlsym(library, "vossken_create"), to: Create.self)
    let close = unsafeBitCast(dlsym(library, "vossken_close"), to: Close.self)
    var bytes = Array(password.utf8)
    let path = strdup(file.path)
    defer { free(path) }
    let answer = try XCTUnwrap(create(path, &bytes, bytes.count))
    let vault = try JSONReader(LibVossken.data(in: Data(bytes: answer, count: strlen(answer))))
    let handle = Int64(try vault.int("handle"))
    let add = unsafeBitCast(dlsym(library, "vossken_add_item"), to: Add.self)
    for item in items {
      var bytes = Array(item.utf8)
      let answer = try XCTUnwrap(add(handle, &bytes, bytes.count))
      _ = try LibVossken.data(in: Data(bytes: answer, count: strlen(answer)))
    }
    _ = close(handle)
    return Data(try vault.string("secretKey").utf8)
  }

  /// The key that the website gets when a passkey is saved.
  static func publicKey(in attestation: Data) throws -> P256.Signing.PublicKey {
    let bytes = [UInt8](attestation)
    let start = try XCTUnwrap(
      bytes.indices.first {
        $0 + 70 <= bytes.count && Array(bytes[$0..<$0 + 3]) == [0x21, 0x58, 0x20]
          && Array(bytes[$0 + 35..<$0 + 38]) == [0x22, 0x58, 0x20]
      })
    return try P256.Signing.PublicKey(
      rawRepresentation: bytes[start + 3..<start + 35] + bytes[start + 38..<start + 70])
  }
}
