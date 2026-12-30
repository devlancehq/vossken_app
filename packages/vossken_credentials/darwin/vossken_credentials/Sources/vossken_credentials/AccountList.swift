import AuthenticationServices
import Foundation

/// The accounts that the system may suggest by itself: websites and usernames as
/// the core lists them, never a password, 2FA code or private key. The system can
/// read them while the vault is locked, so they are only shared if the user turned
/// this on. The AutoFill extension uses the same file.
struct AccountList: Decodable {
  struct Login: Decodable {
    let itemId: String
    let website: String
    let username: String
    let hasPassword: Bool
    let hasTotp: Bool
  }

  struct Passkey: Decodable {
    let itemId: String
    let rpId: String
    let credentialId: String
    let userHandle: String
    let userName: String
  }

  let logins: [Login]
  let passkeys: [Passkey]

  static let empty = AccountList(logins: [], passkeys: [])

  /// Whether the user turned this on, by the app's settings file.
  static func isOn(settings file: URL) -> Bool {
    guard let data = try? Data(contentsOf: file),
      let settings = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return false }
    return settings["suggestAccounts"] as? Bool == true
  }

  /// Every entry names its item, so that the extension knows which one was picked.
  @available(iOS 17.0, macOS 14.0, *)
  var identities: [any ASCredentialIdentity] {
    var all: [any ASCredentialIdentity] = passkeys.compactMap { passkey in
      guard let id = Self.data(passkey.credentialId), let user = Self.data(passkey.userHandle) else { return nil }
      return ASPasskeyCredentialIdentity(
        relyingPartyIdentifier: passkey.rpId, userName: passkey.userName.isEmpty ? passkey.rpId : passkey.userName,
        credentialID: id, userHandle: user, recordIdentifier: passkey.itemId)
    }
    for login in logins {
      let website = ASCredentialServiceIdentifier(identifier: login.website, type: .domain)
      // The system shows nothing but the username, so a login without one can't be told apart.
      if login.hasPassword, !login.username.isEmpty {
        all.append(
          ASPasswordCredentialIdentity(
            serviceIdentifier: website, user: login.username, recordIdentifier: login.itemId))
      }
      if login.hasTotp, #available(iOS 18.0, macOS 15.0, *) {
        all.append(
          ASOneTimeCodeCredentialIdentity(
            serviceIdentifier: website, label: login.username.isEmpty ? login.website : login.username,
            recordIdentifier: login.itemId))
      }
    }
    return all
  }

  /// Replaces what the system knew before.
  @available(iOS 17.0, macOS 14.0, *)
  func share() async throws {
    try await ASCredentialIdentityStore.shared.replaceCredentialIdentities(identities)
  }

  private static func data(_ base64url: String) -> Data? {
    let base64 = base64url.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
    return Data(base64Encoded: base64 + String(repeating: "=", count: (4 - base64.count % 4) % 4))
  }
}
