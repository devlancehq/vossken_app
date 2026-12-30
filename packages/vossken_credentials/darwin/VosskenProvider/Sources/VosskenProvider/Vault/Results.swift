import Foundation

/// Reads one of the core's JSON objects strictly.
struct JSONReader {
  private let object: [String: Any]

  init(_ data: Data) throws {
    guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { throw CoreFailure.unreadable }
    self.object = object
  }

  private init(object: [String: Any]) { self.object = object }

  private func value<T>(_ key: String) throws -> T {
    guard let value = object[key] as? T else { throw CoreFailure.unreadable }
    return value
  }

  func string(_ key: String) throws -> String { try value(key) }
  /// The core leaves out empty values.
  func stringOrEmpty(_ key: String) throws -> String { object[key] == nil ? "" : try value(key) }
  func strings(_ key: String) throws -> [String] { try value(key) }
  func bool(_ key: String) throws -> Bool { try value(key) }
  func boolIfPresent(_ key: String) throws -> Bool? { object[key] == nil ? nil : try value(key) }
  func int(_ key: String) throws -> Int { try value(key) }

  func base64url(_ key: String) throws -> Data {
    guard let data = Data(base64url: try string(key)) else { throw CoreFailure.unreadable }
    return data
  }

  /// A key for a website. The system takes no other length.
  func key(_ key: String) throws -> Data {
    let data = try base64url(key)
    guard data.count == 32 else { throw CoreFailure.unreadable }
    return data
  }

  func objectIfPresent(_ key: String) throws -> JSONReader? {
    object[key] == nil ? nil : JSONReader(object: try value(key))
  }

  func objects(_ key: String) throws -> [JSONReader] {
    let list: [[String: Any]] = try value(key)
    return list.map(JSONReader.init(object:))
  }
}

extension Data {
  init?(base64url text: String) {
    var base64 = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
    base64 += String(repeating: "=", count: (4 - base64.count % 4) % 4)
    self.init(base64Encoded: base64)
  }

  var base64url: String {
    base64EncodedString().replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
  }
}

enum ResultStatus: String {
  case ok, excluded, exists, notSupported, noCredential, notVerified, new, update, refused

  init(_ wire: String) { self = ResultStatus(rawValue: wire) ?? .refused }
}

struct VaultItem: Identifiable, Equatable {
  let id: String
  let rev: String
  let name: String
  let username: String
  let location: [String]
  let matches: Bool
  /// The first website that isn't hidden.
  let website: String
  let hasCode: Bool
  /// Why the item can't be used for this website. Empty if it can.
  let reason: String

  static func list(_ data: Data) throws -> (ResultStatus, [VaultItem]) {
    let json = try JSONReader(data)
    return (
      ResultStatus(try json.string("status")),
      try json.objects("items").map {
        VaultItem(
          id: try $0.string("itemId"), rev: try $0.string("rev"), name: try $0.string("name"),
          username: try $0.string("username"), location: try $0.strings("location"),
          matches: try $0.bool("matches"), website: try $0.string("website"),
          hasCode: try $0.bool("hasTotp"), reason: try $0.stringOrEmpty("reason"))
      }
    )
  }
}

/// The values for one fill.
struct Login: Equatable {
  let username: String
  let password: String
  let code: String
}

/// What saving a login would do.
struct SaveMatches: Equatable {
  let status: ResultStatus
  let items: [VaultItem]
  /// The items have a password, which an update replaces.
  let replaces: Bool
}

struct VaultPasskey: Identifiable, Equatable {
  let itemId: String
  let fieldId: String
  let itemName: String
  let userName: String
  let userDisplayName: String
  let location: [String]

  var id: String { "\(itemId)/\(fieldId)" }

  static func list(_ data: Data) throws -> (ResultStatus, [VaultPasskey]) {
    let json = try JSONReader(data)
    return (
      ResultStatus(try json.string("status")),
      try json.objects("passkeys").map {
        VaultPasskey(
          itemId: try $0.string("itemId"), fieldId: try $0.string("fieldId"),
          itemName: try $0.string("itemName"), userName: try $0.string("userName"),
          userDisplayName: try $0.string("userDisplayName"), location: try $0.strings("location"))
      }
    )
  }
}

/// A new passkey's public part.
struct Registration: Equatable {
  let credentialId: Data
  let attestationObject: Data
  /// Nil if the website didn't ask for keys.
  var prf: PRFAnswer?
}

struct CreateResult: Equatable {
  let status: ResultStatus
  var registration: Registration?
  /// The passkey to replace may protect data, which can't be opened without it.
  var losesData = false
}

struct PRFAnswer: Equatable {
  /// Nil if the website only asked whether it is possible.
  let keys: PRFValues?

  /// Nil if there is no answer.
  init?(_ answer: JSONReader) throws {
    guard let prf = try answer.objectIfPresent("prf") else { return nil }
    keys = try prf.objectIfPresent("results").map {
      PRFValues(first: try $0.key("first"), second: try $0.stringOrEmpty("second").isEmpty ? nil : $0.key("second"))
    }
  }
}

/// A signed answer to a website's sign-in request.
struct Assertion: Equatable {
  let credentialId: Data
  let userHandle: Data
  let authenticatorData: Data
  let signature: Data
  var keys: PRFValues?
}

enum BiometricGate: Equatable {
  case off, ready
  case password(BiometricReason?)
}

/// Why biometrics can't unlock the vault now.
enum BiometricReason: String {
  case restart, fourteenDays, lockout, unknown, changed
}
