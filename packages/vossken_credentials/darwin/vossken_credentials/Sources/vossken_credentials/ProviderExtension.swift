import Foundation

/// The AutoFill extension bundled with the app, without Flutter so it can be
/// tested on its own.
public struct ProviderExtension: Equatable {
  static let extensionPoint = "com.apple.authentication-services-credential-provider-ui"

  public let providesPasskeys: Bool

  /// Other apps can send their passwords straight to this one.
  public let receivesCredentials: Bool

  /// Looks in a bundle's plug-ins folder. Nil if there is no such extension.
  public static func find(in plugIns: URL?) -> ProviderExtension? {
    guard let plugIns,
      let bundles = try? FileManager.default.contentsOfDirectory(
        at: plugIns, includingPropertiesForKeys: nil)
    else { return nil }
    for url in bundles where url.pathExtension == "appex" {
      guard let info = Bundle(url: url)?.infoDictionary?["NSExtension"] as? [String: Any],
        info["NSExtensionPointIdentifier"] as? String == extensionPoint
      else { continue }
      let attributes = info["NSExtensionAttributes"] as? [String: Any]
      let capabilities =
        attributes?["ASCredentialProviderExtensionCapabilities"] as? [String: Any]
      return ProviderExtension(
        providesPasskeys: capabilities?["ProvidesPasskeys"] as? Bool ?? false,
        receivesCredentials: capabilities?["SupportsCredentialExchange"] as? Bool ?? false)
    }
    return nil
  }
}
