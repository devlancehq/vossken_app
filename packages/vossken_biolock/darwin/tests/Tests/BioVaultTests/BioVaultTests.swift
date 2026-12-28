import Foundation
import LocalAuthentication
import Security
import Testing

@testable import BioVault

struct BioVaultTests {
  private let group = "group.com.vossken.app"
  private let binding = "vault:v1|bio-unlock|d1|v1"

  @Test func plaintextIsBindingHashThenSecret() throws {
    let secret = Data(repeating: 7, count: 32)
    let p = try BioVault.plaintext(binding: binding, secret: secret)
    #expect(p.count == 64)
    #expect(try BioVault.secret(from: p, binding: binding) == secret)
  }

  @Test func anotherBindingIsTampered() throws {
    let p = try BioVault.plaintext(binding: binding, secret: Data(repeating: 7, count: 32))
    #expect(throws: BioError.tampered) {
      try BioVault.secret(from: p, binding: "vault:v2|bio-unlock|d1|v1")
    }
    #expect(throws: BioError.tampered) { try BioVault.secret(from: p.prefix(32), binding: binding) }
  }

  @Test func refusesEmptyOrHugeSecrets() {
    #expect(throws: BioError.unknown) { try BioVault.plaintext(binding: binding, secret: Data()) }
    #expect(throws: BioError.unknown) {
      try BioVault.plaintext(binding: binding, secret: Data(repeating: 1, count: 65))
    }
  }

  @Test func blobIsThisDeviceOnlyNotSyncedInTheGroup() {
    let q = BioVault.blobQuery(account: "vault", group: group)
    #expect(q[kSecClass as String] as! CFString == kSecClassGenericPassword)
    #expect(q[kSecAttrService as String] as? String == BioVault.service)
    #expect(q[kSecAttrAccessGroup as String] as? String == group)
    #expect((q[kSecAttrSynchronizable as String] as! CFBoolean) == kCFBooleanFalse)
    #expect((q[kSecUseDataProtectionKeychain as String] as! CFBoolean) == kCFBooleanTrue)
  }

  @Test func keyIsSecureEnclaveBiometryCurrentSetPerAccount() throws {
    let a = try BioVault.keyAttributes(account: "vault", group: group)
    #expect(a[kSecAttrTokenID as String] as! CFString == kSecAttrTokenIDSecureEnclave)
    #expect(a[kSecAttrKeyType as String] as! CFString == kSecAttrKeyTypeECSECPrimeRandom)
    let priv = a[kSecPrivateKeyAttrs as String] as! [String: Any]
    #expect(priv[kSecAttrIsPermanent as String] as? Bool == true)
    #expect(priv[kSecAttrAccessGroup as String] as? String == group)
    #expect(priv[kSecAttrApplicationTag as String] as? Data == BioVault.keyTag("vault"))
    #expect(BioVault.keyTag("vault") != BioVault.keyTag("other"))
  }

  @Test func laErrorsMapToCodes() {
    #expect(BioError(la: .userCancel) == .cancelled)
    #expect(BioError(la: .userFallback) == .cancelled)
    #expect(BioError(la: .systemCancel) == .cancelled)
    #expect(BioError(la: .biometryLockout) == .lockout)
    #expect(BioError(la: .biometryNotEnrolled) == .notEnrolled)
    #expect(BioError(la: .passcodeNotSet) == .unavailable)
    #expect(BioError(la: .invalidContext) == .unknown)
    #expect(BioError.notEnabled.code == "notEnabled")
  }

  @Test func accountNamesAreShortAndPlain() {
    #expect(BioVault.isValidAccount("vault"))
    #expect(!BioVault.isValidAccount("../x"))
    #expect(!BioVault.isValidAccount(""))
  }

  @Test func bootTimeIsInThePast() throws {
    let boot = try BioVault.bootTimeMillis()
    let now = Int64(Date().timeIntervalSince1970 * 1000)
    #expect(boot > 0 && boot <= now)
  }

  @Test func nothingStoredWithoutAnEntitlementIsNotAnError() throws {
    // Unsigned test runner: no access group entitlement → the keychain refuses or finds nothing;
    // either way no blob is reported as present.
    #expect((try? BioVault.hasBlob(account: "vault", group: group)) != true)
  }
}
