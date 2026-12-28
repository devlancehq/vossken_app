// The Keychain and Secure Enclave rules, without Flutter so they can be tested
// on their own.
//
// Each account has a Secure Enclave key that needs the biometrics enrolled when
// it was made. It decrypts `SHA256(binding) ‖ secret`, which is stored in the
// Keychain next to a hash of the enrolled biometric set. Nothing is synced.
import CryptoKit
import Foundation
import LocalAuthentication
import Security

public enum BioError: Error, Equatable {
  case unavailable, notEnrolled, cancelled, lockout, invalidated, tampered, notEnabled, unknown

  /// The FlutterError code shared with Android (BiolockErrorCode in Dart).
  public var code: String { "\(self)" }

  /// LocalAuthentication errors → codes. Too many tries in one prompt (`authenticationFailed`)
  /// counts as cancelled: the system locks out after its own limit.
  public init(la code: LAError.Code) {
    switch code {
    case .userCancel, .appCancel, .systemCancel, .userFallback, .notInteractive,
      .authenticationFailed:
      self = .cancelled
    case .biometryLockout: self = .lockout
    case .biometryNotEnrolled: self = .notEnrolled
    case .biometryNotAvailable, .passcodeNotSet: self = .unavailable
    default: self = .unknown
    }
  }
}

public enum BioVault {
  public static let service = "com.vossken.app.bio-unlock"
  public static let algorithm = SecKeyAlgorithm.eciesEncryptionCofactorVariableIVX963SHA256AESGCM
  public static let maxSecretLength = 64

  public static func keyTag(_ account: String) -> Data {
    Data("com.vossken.app.bio-unlock.v1.\(account)".utf8)
  }

  public static func isValidAccount(_ account: String) -> Bool {
    let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789-_")
    return (1...64).contains(account.count) && account.allSatisfy { allowed.contains($0) }
  }

  // MARK: Plaintext format

  /// `SHA256(binding) ‖ secret`.
  public static func plaintext(binding: String, secret: Data) throws -> Data {
    guard !secret.isEmpty, secret.count <= maxSecretLength else { throw BioError.unknown }
    return Data(SHA256.hash(data: Data(binding.utf8))) + secret
  }

  /// The secret, if the prefix is SHA256(binding) (constant-time compare); else `tampered`.
  public static func secret(from plaintext: Data, binding: String) throws -> Data {
    let want = Data(SHA256.hash(data: Data(binding.utf8)))
    guard plaintext.count > want.count, plaintext.count <= want.count + maxSecretLength else {
      throw BioError.tampered
    }
    var diff: UInt8 = 0
    for (a, b) in zip(plaintext.prefix(want.count), want) { diff |= a ^ b }
    guard diff == 0 else { throw BioError.tampered }
    return Data(plaintext.dropFirst(want.count))
  }

  // MARK: Queries

  public static func blobQuery(account: String, group: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecAttrAccessGroup as String: group,
      kSecAttrSynchronizable as String: kCFBooleanFalse as Any,
      kSecUseDataProtectionKeychain as String: kCFBooleanTrue as Any,
    ]
  }

  public static func keyQuery(account: String, group: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassKey,
      kSecAttrKeyClass as String: kSecAttrKeyClassPrivate,
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrApplicationTag as String: keyTag(account),
      kSecAttrAccessGroup as String: group,
      kSecUseDataProtectionKeychain as String: kCFBooleanTrue as Any,
    ]
  }

  /// `.privateKeyUsage` + `.biometryCurrentSet`, only while a passcode is set, this device only.
  public static func keyAccessControl() throws -> SecAccessControl {
    guard
      let ac = SecAccessControlCreateWithFlags(
        nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
        [.privateKeyUsage, .biometryCurrentSet], nil)
    else { throw BioError.unavailable }
    return ac
  }

  public static func keyAttributes(account: String, group: String) throws -> [String: Any] {
    [
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits as String: 256,
      kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
      kSecUseDataProtectionKeychain as String: kCFBooleanTrue as Any,
      kSecPrivateKeyAttrs as String: [
        kSecAttrIsPermanent as String: true,
        kSecAttrApplicationTag as String: keyTag(account),
        kSecAttrAccessControl as String: try keyAccessControl(),
        kSecAttrAccessGroup as String: group,
      ] as [String: Any],
    ]
  }

  // MARK: Keychain operations (the Secure Enclave parts need a device)

  public struct Blob {
    public let sealed: Data
    public let domainState: Data?
  }

  public static func readBlob(account: String, group: String) throws -> Blob? {
    var q = blobQuery(account: account, group: group)
    q[kSecReturnData as String] = kCFBooleanTrue
    q[kSecReturnAttributes as String] = kCFBooleanTrue
    q[kSecMatchLimit as String] = kSecMatchLimitOne
    var out: CFTypeRef?
    let status = SecItemCopyMatching(q as CFDictionary, &out)
    switch status {
    case errSecSuccess:
      guard let attrs = out as? [String: Any], let data = attrs[kSecValueData as String] as? Data,
        !data.isEmpty
      else { throw BioError.tampered }
      return Blob(sealed: data, domainState: attrs[kSecAttrGeneric as String] as? Data)
    case errSecItemNotFound: return nil
    case errSecInteractionNotAllowed: throw BioError.unavailable  // device locked
    default: throw BioError.unknown
    }
  }

  public static func hasBlob(account: String, group: String) throws -> Bool {
    try readBlob(account: account, group: group) != nil
  }

  public static func saveBlob(account: String, group: String, sealed: Data, domainState: Data?)
    throws
  {
    var add = blobQuery(account: account, group: group)
    add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
    add[kSecValueData as String] = sealed
    if let d = domainState { add[kSecAttrGeneric as String] = d }
    SecItemDelete(blobQuery(account: account, group: group) as CFDictionary)
    guard SecItemAdd(add as CFDictionary, nil) == errSecSuccess else { throw BioError.unknown }
  }

  /// Deletes the key and the blob. No error if none.
  public static func deleteAll(account: String, group: String) throws {
    let a = SecItemDelete(keyQuery(account: account, group: group) as CFDictionary)
    let b = SecItemDelete(blobQuery(account: account, group: group) as CFDictionary)
    for s in [a, b] where s != errSecSuccess && s != errSecItemNotFound {
      throw BioError.unknown
    }
  }

  /// A new Secure Enclave key (any old one deleted first) → its public key.
  public static func createKey(account: String, group: String) throws -> SecKey {
    try deleteAll(account: account, group: group)
    var error: Unmanaged<CFError>?
    guard
      let key = SecKeyCreateRandomKey(
        try keyAttributes(account: account, group: group) as CFDictionary, &error),
      let pub = SecKeyCopyPublicKey(key)
    else {
      error?.release()
      throw BioError.unavailable
    }
    return pub
  }

  public static func encrypt(_ plaintext: Data, with publicKey: SecKey) throws -> Data {
    var error: Unmanaged<CFError>?
    guard let out = SecKeyCreateEncryptedData(publicKey, algorithm, plaintext as CFData, &error)
    else {
      error?.release()
      throw BioError.unknown
    }
    return out as Data
  }

  /// Decrypts with the private key, using [context] (already evaluated: no second prompt).
  /// Key missing → `invalidated`; doesn't decrypt → `tampered`.
  public static func decrypt(_ sealed: Data, account: String, group: String, context: LAContext)
    throws -> Data
  {
    var q = keyQuery(account: account, group: group)
    q[kSecReturnRef as String] = kCFBooleanTrue
    q[kSecUseAuthenticationContext as String] = context
    var ref: CFTypeRef?
    let status = SecItemCopyMatching(q as CFDictionary, &ref)
    guard status == errSecSuccess, let r = ref, CFGetTypeID(r) == SecKeyGetTypeID() else {
      throw status == errSecItemNotFound ? BioError.invalidated : BioError.unknown
    }
    let key = r as! SecKey  // swiftlint:disable:this force_cast
    var error: Unmanaged<CFError>?
    guard let out = SecKeyCreateDecryptedData(key, algorithm, sealed as CFData, &error) else {
      error?.release()
      throw BioError.tampered
    }
    return out as Data
  }

  // MARK: Biometric state

  /// Hash of the enrolled biometric set after [context] was evaluated.
  public static func domainState(_ context: LAContext) -> Data? {
    if #available(iOS 18.0, macOS 15.0, *) {
      return context.domainState.biometry.stateHash
    }
    return context.evaluatedPolicyDomainState
  }

  /// When the device started (ms since the epoch, wall clock).
  public static func bootTimeMillis() throws -> Int64 {
    var tv = timeval()
    var size = MemoryLayout<timeval>.stride
    var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
    guard sysctl(&mib, 2, &tv, &size, nil, 0) == 0, tv.tv_sec > 0 else { throw BioError.unknown }
    return Int64(tv.tv_sec) * 1000 + Int64(tv.tv_usec) / 1000
  }
}
