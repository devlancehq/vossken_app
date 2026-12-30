import Darwin
import Foundation
import MachO

/// The core refused a call, or its answer couldn't be read.
struct CoreFailure: Error, Equatable {
  let code: String

  static let wrongPassword = "WRONG_PASSWORD"
  static let conflict = "CONFLICT"
  static let notFound = "NOT_FOUND"
  static let locked = "LOCKED"

  static let unreadable = CoreFailure(code: "INTERNAL")
}

enum CoreRequest: String {
  case candidates = "vossken_cred_candidates"
  case fill = "vossken_cred_fill"
  case saveMatches = "vossken_cred_save_matches"
  case save = "vossken_cred_save"
  case createPasskey = "vossken_passkey_create"
  case listPasskeys = "vossken_passkey_list"
  case getPasskey = "vossken_passkey_get"
}

/// The core's functions that a sheet needs. Every call blocks. Answers are the
/// core's JSON.
protocol Core: AnyObject {
  func open(path: String) throws -> Data
  func status(_ handle: Int64) throws -> Data
  func unlock(_ handle: Int64, password: Data, secretKey: Data) throws
  func unlock(_ handle: Int64, masterKey: Data, secretKey: Data) throws
  func call(_ request: CoreRequest, _ handle: Int64, _ json: Data) throws -> Data
  /// The names of all logins and passkeys, without hidden values.
  func identities(_ handle: Int64) throws -> Data
  func biometricRules(_ json: Data) throws -> Data
  func lock(_ handle: Int64)
  func close(_ handle: Int64)
}

/// The library from the containing app, so that there is only one copy of it.
final class LibVossken: Core {
  private typealias Bytes = UnsafeMutablePointer<UInt8>
  private typealias Text = UnsafeMutablePointer<CChar>
  private typealias VersionCall = @convention(c) () -> Text?
  private typealias PathCall = @convention(c) (Text?) -> Text?
  private typealias HandleCall = @convention(c) (Int64) -> Text?
  private typealias SecretsCall = @convention(c) (Int64, Bytes?, Int, Bytes?, Int) -> Text?
  private typealias JSONCall = @convention(c) (Int64, Bytes?, Int) -> Text?
  private typealias RulesCall = @convention(c) (Bytes?, Int) -> Text?
  private typealias FreeCall = @convention(c) (Text?) -> Void

  static let abi = 1

  /// Nil if the library is missing or isn't the version this code was written for.
  static let shared: LibVossken? = try? LibVossken(library: containingAppLibrary(Bundle.main.bundleURL))

  private let library: UnsafeMutableRawPointer
  private let free: FreeCall

  /// The app's `Frameworks` folder is next to the `PlugIns` folder with the extension.
  static func containingAppLibrary(_ extensionBundle: URL) -> URL {
    extensionBundle.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Frameworks/vossken.framework/vossken")
  }

  init(library url: URL) throws {
    // On the Mac the sandbox doesn't let an extension read the app's files, so
    // there the library is linked and already loaded.
    let path = url.resolvingSymlinksInPath().path
    guard let library = dlopen(path, RTLD_NOW | RTLD_NOLOAD) ?? Self.loaded(inside: url) ?? dlopen(path, RTLD_NOW | RTLD_LOCAL)
    else { throw CoreFailure.unreadable }
    self.library = library
    guard let free = dlsym(library, "vossken_free_string") else { throw CoreFailure.unreadable }
    self.free = unsafeBitCast(free, to: FreeCall.self)
    let version = try answer(function("vossken_version", VersionCall.self)())
    guard try JSONReader(version).int("abi") == Self.abi else { throw CoreFailure.unreadable }
  }

  private static func loaded(inside url: URL) -> UnsafeMutableRawPointer? {
    let folder = url.deletingLastPathComponent().standardizedFileURL.path + "/"
    for index in 0..<_dyld_image_count() {
      guard let name = _dyld_get_image_name(index) else { continue }
      if String(cString: name).hasPrefix(folder) { return dlopen(name, RTLD_NOW | RTLD_NOLOAD) }
    }
    return nil
  }

  private func function<T>(_ name: String, _: T.Type) throws -> T {
    guard let symbol = dlsym(library, name) else { throw CoreFailure.unreadable }
    return unsafeBitCast(symbol, to: T.self)
  }

  /// Takes the data out of an answer and frees the answer, which wipes it.
  private func answer(_ text: Text?) throws -> Data {
    guard let text else { throw CoreFailure.unreadable }
    defer { free(text) }
    return try Self.data(in: Data(bytesNoCopy: text, count: strlen(text), deallocator: .none))
  }

  static func data(in answer: Data) throws -> Data {
    guard let object = try? JSONSerialization.jsonObject(with: answer) as? [String: Any],
      let ok = object["ok"] as? Bool
    else { throw CoreFailure.unreadable }
    guard ok else {
      let error = object["error"] as? [String: Any]
      throw CoreFailure(code: error?["code"] as? String ?? CoreFailure.unreadable.code)
    }
    guard let data = object["data"] as? [String: Any] else { return Data("{}".utf8) }
    return try JSONSerialization.data(withJSONObject: data)
  }

  /// Hands over a copy that is wiped after the call.
  private func withCopy<T>(of data: Data, _ body: (Bytes?, Int) throws -> T) rethrows -> T {
    guard !data.isEmpty else { return try body(nil, 0) }
    let copy = Bytes.allocate(capacity: data.count)
    data.copyBytes(to: copy, count: data.count)
    defer {
      memset_s(copy, data.count, 0, data.count)
      copy.deallocate()
    }
    return try body(copy, data.count)
  }

  func open(path: String) throws -> Data {
    let open = try function("vossken_open", PathCall.self)
    return try path.withCString { try answer(open(UnsafeMutablePointer(mutating: $0))) }
  }

  func status(_ handle: Int64) throws -> Data {
    try answer(function("vossken_status", HandleCall.self)(handle))
  }

  func unlock(_ handle: Int64, password: Data, secretKey: Data) throws {
    try unlock("vossken_unlock", handle, password, secretKey)
  }

  func unlock(_ handle: Int64, masterKey: Data, secretKey: Data) throws {
    try unlock("vossken_unlock_with_master_key", handle, masterKey, secretKey)
  }

  private func unlock(_ name: String, _ handle: Int64, _ secret: Data, _ secretKey: Data) throws {
    let unlock = try function(name, SecretsCall.self)
    _ = try withCopy(of: secret) { first, firstCount in
      try withCopy(of: secretKey) { second, secondCount in
        try answer(unlock(handle, first, firstCount, second, secondCount))
      }
    }
  }

  func call(_ request: CoreRequest, _ handle: Int64, _ json: Data) throws -> Data {
    let call = try function(request.rawValue, JSONCall.self)
    return try withCopy(of: json) { try answer(call(handle, $0, $1)) }
  }

  func identities(_ handle: Int64) throws -> Data {
    try answer(function("vossken_cred_identities", HandleCall.self)(handle))
  }

  func biometricRules(_ json: Data) throws -> Data {
    let rules = try function("vossken_bio_rules", RulesCall.self)
    return try withCopy(of: json) { try answer(rules($0, $1)) }
  }

  func lock(_ handle: Int64) {
    _ = try? answer(function("vossken_lock", HandleCall.self)(handle))
  }

  func close(_ handle: Int64) {
    _ = try? answer(function("vossken_close", HandleCall.self)(handle))
  }
}
