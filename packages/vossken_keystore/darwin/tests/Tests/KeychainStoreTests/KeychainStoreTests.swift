import Foundation
import Security
import Testing

@testable import KeychainStore

struct KeychainStoreTests {
  private let group = "group.com.vossken.app"

  @Test func refusesEmptyAccessGroup() {
    #expect(throws: KeychainError.unavailable) { try KeychainStore(accessGroup: "") }
  }

  @Test func everyQueryIsThisDeviceOnlyNotSyncedInTheGroup() throws {
    let q = try KeychainStore(accessGroup: group).baseQuery(account: "vault")
    #expect(q[kSecClass as String] as! CFString == kSecClassGenericPassword)
    #expect(q[kSecAttrService as String] as? String == KeychainStore.service)
    #expect(q[kSecAttrAccount as String] as? String == "vault")
    #expect(q[kSecAttrAccessGroup as String] as? String == group)
    #expect(q[kSecAttrSynchronizable as String] as! CFBoolean == kCFBooleanFalse)
    #expect(q[kSecUseDataProtectionKeychain as String] as! CFBoolean == kCFBooleanTrue)
  }

  @Test func savesWhenUnlockedThisDeviceOnly() {
    let a = KeychainStore.protectionAttributes
    #expect(a[kSecAttrAccessible as String] as! CFString == kSecAttrAccessibleWhenUnlockedThisDeviceOnly)
    #expect(a.count == 1)
  }

  @Test func accountNamesAreShortAndPlain() {
    #expect(KeychainStore.isValidAccount("vault"))
    #expect(KeychainStore.isValidAccount("vault-2_a"))
    #expect(!KeychainStore.isValidAccount(""))
    #expect(!KeychainStore.isValidAccount("Vault"))
    #expect(!KeychainStore.isValidAccount("../x"))
    #expect(!KeychainStore.isValidAccount(String(repeating: "a", count: 65)))
  }

  @Test func refusesBadInputBeforeTouchingTheKeychain() throws {
    let store = try KeychainStore(accessGroup: group)
    #expect(throws: KeychainError.unknown) { try store.save(account: "../x", value: Data([1])) }
    #expect(throws: KeychainError.unknown) { try store.save(account: "vault", value: Data()) }
    #expect(throws: KeychainError.unknown) {
      try store.save(account: "vault", value: Data(count: KeychainStore.maxValueLength + 1))
    }
    #expect(throws: KeychainError.unknown) { try store.read(account: "") }
    #expect(throws: KeychainError.unknown) { try store.delete(account: "a b") }
  }

  @Test func mapsStatusCodes() {
    #expect(KeychainError(status: errSecMissingEntitlement) == .unavailable)
    #expect(KeychainError(status: errSecNotAvailable) == .unavailable)
    #expect(KeychainError(status: errSecInteractionNotAllowed) == .accessDenied)
    #expect(KeychainError(status: errSecAuthFailed) == .accessDenied)
    #expect(KeychainError(status: errSecDecode) == .corrupted)
    #expect(KeychainError(status: errSecParam) == .unknown)
    #expect(KeychainError.accessDenied.code == "accessDenied")
  }

  /// Without a signed app + entitlement, the data-protection keychain refuses: the store
  /// must report that as an error, never as "no key stored".
  @Test func unsignedTestHostFailsClosed() throws {
    let store = try KeychainStore(accessGroup: "TEST.invalid.group")
    #expect(throws: KeychainError.self) { try store.read(account: "vault") }
  }

  /// deleteAll covers every class, only in our access group, synced or not.
  @Test func deleteAllMatchesEveryClassInTheGroupOnly() throws {
    let store = try KeychainStore(accessGroup: group)
    #expect(KeychainStore.allClasses.count == 5)
    for itemClass in KeychainStore.allClasses {
      let q = store.groupQuery(itemClass)
      #expect(q[kSecClass as String] as! CFString == itemClass)
      #expect(q[kSecAttrAccessGroup as String] as? String == group)
      #expect(q[kSecAttrSynchronizable as String] as! CFString == kSecAttrSynchronizableAny)
      #expect(q[kSecUseDataProtectionKeychain as String] as! CFBoolean == kCFBooleanTrue)
      #expect(q[kSecAttrService as String] == nil)
      #expect(q[kSecAttrAccount as String] == nil)
      #expect(q.count == 4)
    }
  }

  @Test func unsignedTestHostDeleteAllFailsClosed() throws {
    let store = try KeychainStore(accessGroup: "TEST.invalid.group")
    #expect(throws: KeychainError.self) { try store.deleteAll() }
  }

  @Test func installMarkerIsABoolInItsOwnDefaults() throws {
    let name = "vossken.test.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: name))
    defer { defaults.removePersistentDomain(forName: name) }
    let marker = InstallMarker(defaults: defaults)
    #expect(!marker.isSet)
    marker.set()
    #expect(marker.isSet)
    #expect(defaults.object(forKey: InstallMarker.key) as? Bool == true)
  }
}
