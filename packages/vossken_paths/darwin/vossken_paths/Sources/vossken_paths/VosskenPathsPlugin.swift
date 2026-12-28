#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif
import Foundation

/// Vault location on iOS + macOS: the App Group container, `Library/Application Support/Vault/`.
/// The group id comes from the app's Info.plist key `VosskenAppGroup` (= build setting
/// VOSSKEN_APP_GROUP). Until the App Group is switched on it is empty and every call fails
/// closed with "appGroupNotConfigured"; there is no fallback location.
public class VosskenPathsPlugin: NSObject, FlutterPlugin, PathsHostApi {
  static let appGroupInfoKey = "VosskenAppGroup"

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    PathsHostApiSetup.setUp(binaryMessenger: messenger, api: VosskenPathsPlugin())
  }

  func vaultDirectory() throws -> String {
    guard
      let group = Bundle.main.object(forInfoDictionaryKey: Self.appGroupInfoKey) as? String,
      !group.isEmpty,
      let container = FileManager.default.containerURL(
        forSecurityApplicationGroupIdentifier: group)
    else {
      throw PigeonError(code: "appGroupNotConfigured", message: nil, details: nil)
    }
    let dir = container.appendingPathComponent(VaultDirectory.relativePath, isDirectory: true)
    do {
      return try VaultDirectory.prepare(dir).path
    } catch {
      throw PigeonError(code: "failed", message: nil, details: nil)
    }
  }

  func deviceModel() throws -> String {
    #if os(iOS)
      return UIDevice.current.model
    #else
      return "Mac"
    #endif
  }
}
