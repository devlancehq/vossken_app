// The Keychain rules, without Flutter so they can be tested on their own. Items
// are readable only while the device is unlocked, never leave the device and
// are shared with extensions through the access group.
import Foundation
import Security

public enum KeychainError: Error, Equatable {
  /// No usable keychain for this build: missing entitlement / App Group, not available.
  case unavailable
  /// The OS refused (device locked, user interaction not allowed, auth failed).
  case accessDenied
  /// The stored item has the wrong shape.
  case corrupted
  /// Anything else.
  case unknown

  /// Maps an OSStatus to the four codes the app knows. `errSecSuccess` and
  /// `errSecItemNotFound` are handled by the caller and never reach this.
  public init(status: OSStatus) {
    switch status {
    case errSecMissingEntitlement, errSecNotAvailable, errSecNoSuchKeychain:
      self = .unavailable
    case errSecInteractionNotAllowed, errSecAuthFailed, errSecUserCanceled:
      self = .accessDenied
    case errSecDecode:
      self = .corrupted
    default:
      self = .unknown
    }
  }

  /// The FlutterError code shared with Android (KeystoreErrorCode in Dart).
  public var code: String {
    switch self {
    case .unavailable: return "unavailable"
    case .accessDenied: return "accessDenied"
    case .corrupted: return "corrupted"
    case .unknown: return "unknown"
    }
  }
}

public struct KeychainStore {
  public static let service = "com.vossken.app.secret-key"

  /// Largest value accepted on save. A display-form Secret Key is 35 bytes; this only stops
  /// garbage from being stored.
  public static let maxValueLength = 256

  public let accessGroup: String

  /// [accessGroup] must be non-empty (the App Group). There is no "no group" mode: without
  /// it the later extension couldn't read the key, so the store fails closed instead.
  public init(accessGroup: String) throws {
    guard !accessGroup.isEmpty else { throw KeychainError.unavailable }
    self.accessGroup = accessGroup
  }

  /// Accounts are short fixed names chosen by the app (e.g. "vault").
  public static func isValidAccount(_ account: String) -> Bool {
    let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789-_")
    return (1...64).contains(account.count) && account.allSatisfy { allowed.contains($0) }
  }

  /// The attributes that identify the item. Shared by every call.
  public func baseQuery(account: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: Self.service,
      kSecAttrAccount as String: account,
      kSecAttrAccessGroup as String: accessGroup,
      kSecAttrSynchronizable as String: kCFBooleanFalse as Any,
      kSecUseDataProtectionKeychain as String: kCFBooleanTrue as Any,
    ]
  }

  /// What a save writes besides the value.
  public static var protectionAttributes: [String: Any] {
    [kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
  }

  /// Saves or replaces the value. Replacing is one SecItemUpdate, so there is never a moment
  /// without a stored key.
  public func save(account: String, value: Data) throws {
    guard Self.isValidAccount(account), !value.isEmpty, value.count <= Self.maxValueLength
    else { throw KeychainError.unknown }
    var add = baseQuery(account: account)
    add.merge(Self.protectionAttributes) { _, new in new }
    add[kSecValueData as String] = value
    let status = SecItemAdd(add as CFDictionary, nil)
    if status == errSecSuccess { return }
    guard status == errSecDuplicateItem else { throw KeychainError(status: status) }

    var update = Self.protectionAttributes
    update[kSecValueData as String] = value
    let updated = SecItemUpdate(baseQuery(account: account) as CFDictionary, update as CFDictionary)
    guard updated == errSecSuccess else { throw KeychainError(status: updated) }
  }

  /// The stored value, or nil if none.
  public func read(account: String) throws -> Data? {
    guard Self.isValidAccount(account) else { throw KeychainError.unknown }
    var query = baseQuery(account: account)
    query[kSecReturnData as String] = kCFBooleanTrue
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var out: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &out)
    switch status {
    case errSecSuccess:
      guard let data = out as? Data, !data.isEmpty, data.count <= Self.maxValueLength else {
        throw KeychainError.corrupted
      }
      return data
    case errSecItemNotFound:
      return nil
    default:
      throw KeychainError(status: status)
    }
  }

  /// Deletes the value. No error if none is stored.
  public func delete(account: String) throws {
    guard Self.isValidAccount(account) else { throw KeychainError.unknown }
    let status = SecItemDelete(baseQuery(account: account) as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
      throw KeychainError(status: status)
    }
  }

  // MARK: - Leftovers of an earlier install

  /// Every keychain class. [deleteAll] clears each one in the access group, so an item a later
  /// version adds is covered too.
  public static let allClasses: [CFString] = [
    kSecClassGenericPassword, kSecClassInternetPassword, kSecClassKey, kSecClassCertificate,
    kSecClassIdentity,
  ]

  /// Matches every item of [itemClass] in this app's access group: any service, account or tag,
  /// synchronizable or not. Only for [deleteAll].
  public func groupQuery(_ itemClass: CFString) -> [String: Any] {
    [
      kSecClass as String: itemClass,
      kSecAttrAccessGroup as String: accessGroup,
      kSecAttrSynchronizable as String: kSecAttrSynchronizableAny,
      kSecUseDataProtectionKeychain as String: kCFBooleanTrue as Any,
    ]
  }

  /// Deletes every item in this app's access group: the Secret Key, the sync login and the
  /// biometric blob + Secure Enclave key (vossken_biolock uses the same group). Keychain items
  /// outlive an uninstall on iOS and macOS; the app calls this at start only when its install
  /// marker is missing and no vault file exists. No error if nothing is stored.
  public func deleteAll() throws {
    for itemClass in Self.allClasses {
      let status = SecItemDelete(groupQuery(itemClass) as CFDictionary)
      guard status == errSecSuccess || status == errSecItemNotFound else {
        throw KeychainError(status: status)
      }
    }
  }
}

/// Remembers in UserDefaults that this install has run. An uninstall deletes
/// UserDefaults but not Keychain items, so without the mark any item found
/// belongs to an earlier install.
public struct InstallMarker {
  public static let key = "com.vossken.app.installed"

  private let defaults: UserDefaults

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  public var isSet: Bool { defaults.bool(forKey: Self.key) }

  public func set() { defaults.set(true, forKey: Self.key) }
}
