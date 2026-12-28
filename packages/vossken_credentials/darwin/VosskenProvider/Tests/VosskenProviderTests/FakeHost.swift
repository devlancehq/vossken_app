import Foundation

@testable import VosskenProvider

final class FakeHost: CredentialsHost {
  var folder: URL
  var secretKey: Data?
  var biometricEnabled = false
  var outcome = BiometricOutcome.failed
  var binding: String?
  let biometricKind = BiometricKind.touchID
  let biometricsAvailable = true

  init(folder: URL) { self.folder = folder }

  func vaultDirectory() -> URL { folder }
  func readSecretKey() -> Data? { secretKey }
  func bootTimeMillis() -> Int64 { 1_000_000 }
  func deleteBiometricKey() { biometricEnabled = false }

  func unlockWithBiometrics(binding: String, reason: String, cancel: String) async -> BiometricOutcome {
    self.binding = binding
    return outcome
  }
}
