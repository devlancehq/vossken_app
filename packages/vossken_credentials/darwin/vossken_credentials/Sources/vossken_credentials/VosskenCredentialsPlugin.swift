#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif
import AuthenticationServices
import Foundation

/// Reads whether the user turned on the app's AutoFill extension and opens the
/// settings for it. Shares the list of accounts with the system.
public class VosskenCredentialsPlugin: NSObject, FlutterPlugin, CredentialsHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let plugin = VosskenCredentialsPlugin()
    CredentialsHostApiSetup.setUp(binaryMessenger: messenger, api: plugin)
    let flutterApi = CredentialsFlutterApi(binaryMessenger: messenger)
    CredentialOffer.shared.onOffer = { Task { try? await flutterApi.offered() } }
    #if os(iOS)
      registrar.addSceneDelegate(plugin)
    #endif
  }

  private static func provider() -> ProviderExtension? {
    guard #available(iOS 17.0, macOS 14.0, *) else { return nil }
    return ProviderExtension.find(in: Bundle.main.builtInPlugInsURL)
  }

  /// The system's version if it is too old for the extension.
  private static var outdatedSystem: String? {
    if #available(iOS 17.0, macOS 14.0, *) { return nil }
    return String(ProcessInfo.processInfo.operatingSystemVersion.majorVersion)
  }

  func status() async throws -> StatusMessage {
    guard let provider = Self.provider() else {
      return StatusMessage(
        supported: false, passwordsEnabled: false, passkeysEnabled: false,
        passkeysSupported: false, outdatedSystem: Self.outdatedSystem)
    }
    // One switch covers passwords and passkeys.
    let enabled = await ASCredentialIdentityStore.shared.state().isEnabled
    return StatusMessage(
      supported: true, passwordsEnabled: enabled,
      passkeysEnabled: enabled && provider.providesPasskeys,
      passkeysSupported: provider.providesPasskeys)
  }

  func openSystemSettings() async throws {
    guard #available(iOS 17.0, macOS 14.0, *), Self.provider() != nil,
      (try? await ASSettingsHelper.openCredentialProviderAppSettings()) != nil
    else {
      throw Self.unavailable
    }
  }

  func shareAccounts(accounts: FlutterStandardTypedData) async throws {
    guard #available(iOS 17.0, macOS 14.0, *), await isEnabled,
      let list = try? JSONDecoder().decode(AccountList.self, from: accounts.data)
    else { throw Self.unavailable }
    try await share(list)
  }

  func forgetAccounts() async throws {
    // The system uses no list of an extension that is off.
    guard #available(iOS 17.0, macOS 14.0, *), await isEnabled else { return }
    try await share(.empty)
  }

  private var isEnabled: Bool {
    get async {
      guard Self.provider() != nil else { return false }
      return await ASCredentialIdentityStore.shared.state().isEnabled
    }
  }

  @available(iOS 17.0, macOS 14.0, *)
  private func share(_ list: AccountList) async throws {
    #if os(iOS)
      await Self.waitForForeground()
    #endif
    do { try await list.share() } catch { throw Self.unavailable }
  }

  #if os(iOS)
    /// The system refuses changes from an app in the background.
    @MainActor
    private static func waitForForeground() async {
      guard UIApplication.shared.applicationState == .background else { return }
      let foreground = NotificationCenter.default.notifications(named: UIApplication.willEnterForegroundNotification)
      for await _ in foreground { return }
    }
  #endif

  func canReceive() throws -> Bool {
    guard #available(iOS 26.0, macOS 26.0, *) else { return false }
    return Self.provider()?.receivesCredentials == true
  }

  func systemVersion() throws -> String {
    let version = ProcessInfo.processInfo.operatingSystemVersion
    return "\(version.majorVersion).\(version.minorVersion)"
  }

  func hasOffer() throws -> Bool { CredentialOffer.shared.isWaiting }

  func receive() async throws -> ReceivedMessage? {
    guard #available(iOS 26.0, macOS 26.0, *) else { throw Self.unavailable }
    do {
      guard let received = try await CredentialOffer.shared.receive() else { return nil }
      return ReceivedMessage(
        data: FlutterStandardTypedData(bytes: received.json), sender: received.sender)
    } catch {
      throw Self.unavailable
    }
  }

  private static var unavailable: PigeonError {
    PigeonError(code: "unavailable", message: nil, details: nil)
  }
}

#if os(iOS)
  extension VosskenCredentialsPlugin: FlutterSceneLifeCycleDelegate {
    public func scene(
      _ scene: UIScene, willConnectTo session: UISceneSession,
      options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
      connectionOptions?.userActivities.contains { CredentialOffer.shared.accept($0) } ?? false
    }

    public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
      CredentialOffer.shared.accept(userActivity)
    }
  }
#endif
