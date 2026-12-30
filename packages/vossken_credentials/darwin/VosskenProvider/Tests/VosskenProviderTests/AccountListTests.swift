import AuthenticationServices
import XCTest

@testable import VosskenProvider

final class AccountListTests: XCTestCase {
  func testNamesEveryAccount() throws {
    let list = try JSONDecoder().decode(
      AccountList.self,
      from: Data(
        """
        {"logins":[
          {"itemId":"a","website":"example.com","username":"anna","hasPassword":true,"hasTotp":true},
          {"itemId":"b","website":"example.org","username":"","hasPassword":true,"hasTotp":true},
          {"itemId":"c","website":"example.net","username":"carl","hasPassword":true,"hasTotp":false}],
        "passkeys":[
          {"itemId":"a","fieldId":"f","rpId":"example.com","credentialId":"_-8","userHandle":"dXNlcg","userName":"anna"},
          {"itemId":"d","fieldId":"g","rpId":"example.org","credentialId":"AQ","userHandle":"Ag","userName":""},
          {"itemId":"e","fieldId":"h","rpId":"example.org","credentialId":"?","userHandle":"Ag","userName":"x"}]}
        """.utf8))
    let identities = list.identities

    let passkeys = identities.compactMap { $0 as? ASPasskeyCredentialIdentity }
    XCTAssertEqual(passkeys.map(\.userName), ["anna", "example.org"])
    XCTAssertEqual(passkeys.map(\.recordIdentifier), ["a", "d"])
    XCTAssertEqual(passkeys[0].credentialID, Data([0xff, 0xef]))
    XCTAssertEqual(passkeys[0].userHandle, Data("user".utf8))

    let passwords = identities.compactMap { $0 as? ASPasswordCredentialIdentity }
    XCTAssertEqual(passwords.map(\.user), ["anna", "carl"])
    XCTAssertEqual(passwords.map(\.serviceIdentifier.identifier), ["example.com", "example.net"])
    XCTAssertEqual(passwords.map(\.recordIdentifier), ["a", "c"])

    if #available(macOS 15.0, iOS 18.0, *) {
      let codes = identities.compactMap { $0 as? ASOneTimeCodeCredentialIdentity }
      XCTAssertEqual(codes.map(\.label), ["anna", "example.org"])
      XCTAssertEqual(codes.map(\.recordIdentifier), ["a", "b"])
    }
    XCTAssertTrue(AccountList.empty.identities.isEmpty)
  }

  func testIsOffWithoutReadableSettings() {
    XCTAssertFalse(AccountList.isOn(settings: URL(fileURLWithPath: "/nowhere/settings.json")))
  }
}
