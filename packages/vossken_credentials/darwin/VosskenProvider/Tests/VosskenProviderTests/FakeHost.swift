import Foundation

@testable import VosskenProvider

final class FakeHost: CredentialsHost {
  var folder: URL
  var secretKey: Data?
  var biometricEnabled = false
  var outcome = BiometricOutcome.failed
  var binding: String?
  var shared: [AccountList] = []
  let biometricKind = BiometricKind.touchID
  let biometricsAvailable = true

  init(folder: URL) { self.folder = folder }

  func vaultDirectory() -> URL { folder }
  func readSecretKey() -> Data? { secretKey }
  func bootTimeMillis() -> Int64 { 1_000_000 }
  func deleteBiometricKey() { biometricEnabled = false }
  func shareAccounts(_ accounts: AccountList) { shared.append(accounts) }

  /// Writes the app's settings file, which is next to the vault's folder.
  func setSuggestAccounts(_ value: Any?) throws {
    try JSONSerialization.data(withJSONObject: ["suggestAccounts": value].compactMapValues { $0 })
      .write(to: folder.deletingLastPathComponent().appendingPathComponent("settings.json"))
  }

  func unlockWithBiometrics(binding: String, reason: String, cancel: String) async -> BiometricOutcome {
    self.binding = binding
    return outcome
  }
}
