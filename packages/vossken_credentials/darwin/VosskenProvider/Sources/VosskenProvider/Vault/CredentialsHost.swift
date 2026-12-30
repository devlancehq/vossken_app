import Foundation
import LocalAuthentication

enum BiometricKind {
  case faceID, touchID, opticID, none
}

enum BiometricOutcome {
  case unlocked(masterKey: Data)
  case cancelled, lockout, changed, failed
}

/// What the app keeps on this device outside the vault file.
protocol CredentialsHost {
  /// The folder with the vault file.
  func vaultDirectory() throws -> URL
  func readSecretKey() throws -> Data?
  var biometricKind: BiometricKind { get }
  var biometricsAvailable: Bool { get }
  var biometricEnabled: Bool { get }
  func bootTimeMillis() -> Int64
  func unlockWithBiometrics(binding: String, reason: String, cancel: String) async -> BiometricOutcome
  func deleteBiometricKey()
  /// Tells the system which accounts it may suggest.
  func shareAccounts(_ accounts: AccountList) async
}

/// Shares the App Group with the app.
struct AppGroupHost: CredentialsHost {
  /// The same account as in the app.
  private static let account = "vault"

  private let group: String

  init?(bundle: Bundle = .main) {
    guard let group = bundle.object(forInfoDictionaryKey: "VosskenAppGroup") as? String, !group.isEmpty
    else { return nil }
    self.group = group
  }

  func vaultDirectory() throws -> URL {
    guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
    else { throw KeychainError.unavailable }
    return container.appendingPathComponent(VaultDirectory.relativePath, isDirectory: true)
  }

  func readSecretKey() throws -> Data? {
    try KeychainStore(accessGroup: group).read(account: Self.account)
  }

  var biometricKind: BiometricKind {
    let context = LAContext()
    _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    switch context.biometryType {
    case .faceID: return .faceID
    case .touchID: return .touchID
    case .opticID: return .opticID
    default: return .none
    }
  }

  var biometricsAvailable: Bool {
    var error: NSError?
    if LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) { return true }
    // Unlocking reports the lockout.
    return (error as? LAError)?.code == .biometryLockout
  }

  var biometricEnabled: Bool {
    (try? BioVault.hasBlob(account: Self.account, group: group)) ?? false
  }

  func bootTimeMillis() -> Int64 { (try? BioVault.bootTimeMillis()) ?? -1 }

  func unlockWithBiometrics(binding: String, reason: String, cancel: String) async -> BiometricOutcome {
    guard let blob = try? BioVault.readBlob(account: Self.account, group: group) else { return .failed }
    let context = LAContext()
    context.localizedCancelTitle = cancel
    // The sheet has the password field.
    context.localizedFallbackTitle = ""
    do {
      guard try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
      else { return .cancelled }
      // The stored hash of the enrolled biometrics isn't compared here: the system gives an
      // extension another hash than the app. The key itself stops working when they change.
      let plaintext = try BioVault.decrypt(blob.sealed, account: Self.account, group: group, context: context)
      return .unlocked(masterKey: try BioVault.secret(from: plaintext, binding: binding))
    } catch {
      switch (error as? BioError) ?? (error as? LAError).map({ BioError(la: $0.code) }) {
      case .cancelled: return .cancelled
      case .lockout: return .lockout
      case .invalidated, .tampered: return .changed
      default: return .failed
      }
    }
  }

  func deleteBiometricKey() {
    try? BioVault.deleteAll(account: Self.account, group: group)
  }

  func shareAccounts(_ accounts: AccountList) async { try? await accounts.share() }
}
