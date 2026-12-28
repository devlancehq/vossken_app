#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif
import Foundation

/// Secrets in the Keychain. The access group is the App Group from Info.plist
/// (`VosskenAppGroup`); without one every call fails. Errors carry only a code.
public class VosskenKeystorePlugin: NSObject, FlutterPlugin, KeystoreHostApi {
  static let appGroupInfoKey = "VosskenAppGroup"

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    KeystoreHostApiSetup.setUp(binaryMessenger: messenger, api: VosskenKeystorePlugin())
  }

  private static func store() throws -> KeychainStore {
    let group = Bundle.main.object(forInfoDictionaryKey: appGroupInfoKey) as? String ?? ""
    return try KeychainStore(accessGroup: group)
  }

  /// Runs [body] on a background thread and maps every failure to a code-only PigeonError.
  private static func run<T: Sendable>(_ body: @escaping @Sendable () throws -> T) async throws -> T {
    do {
      return try await Task.detached(priority: .userInitiated) { try body() }.value
    } catch let e as KeychainError {
      throw PigeonError(code: e.code, message: nil, details: nil)
    } catch {
      throw PigeonError(code: KeychainError.unknown.code, message: nil, details: nil)
    }
  }

  /// KNOWN LIMIT: the bytes arrive as a Foundation `Data` made by the platform channel; it
  /// can't be wiped reliably (copy-on-write). It is released when this call returns.
  func save(account: String, secret: FlutterStandardTypedData) async throws {
    let value = secret.data
    try await Self.run { try Self.store().save(account: account, value: value) }
  }

  func read(account: String) async throws -> FlutterStandardTypedData? {
    let data = try await Self.run { try Self.store().read(account: account) }
    return data.map { FlutterStandardTypedData(bytes: $0) }
  }

  func delete(account: String) async throws {
    try await Self.run { try Self.store().delete(account: account) }
  }

  func isInstallMarked() throws -> Bool { InstallMarker().isSet }

  func markInstall() throws { InstallMarker().set() }

  /// Only the app's start-up calls this, after it checked that no vault file exists.
  func deleteAll() async throws {
    try await Self.run { try Self.store().deleteAll() }
  }
}
