import Foundation

/// Values that a website sends to get keys from a passkey, or those keys.
struct PRFValues: Equatable {
  let first: Data
  var second: Data?
}

/// A website's request for keys from a passkey (WebAuthn PRF).
struct PRFRequest: Equatable {
  /// Nil if the website only asks whether it is possible.
  var values: PRFValues?
  /// Values for certain passkeys, by credential ID. They go before [values].
  var byCredential: [Data: PRFValues] = [:]
}

struct SignInRequest: Equatable {
  let website: String
  let clientDataHash: Data
  /// The passkeys the website accepts. Empty for any.
  let allowed: [Data]
  /// The website also takes a password.
  var acceptsPassword = false
  var prf: PRFRequest?
}

struct CreateRequest: Equatable {
  let website: String
  let userName: String
  let userHandle: Data
  /// The website already knows these passkeys and wants no second one.
  let excluded: [Data]
  /// Whether the website accepts the one kind of key that the core makes.
  let supported: Bool
  var prf: PRFRequest?
}

struct FillRequest: Equatable {
  enum Kind { case login, code }

  /// Empty if the system didn't name one.
  let website: String
  let kind: Kind
  /// Opened from the menu of a text field, which gets the answer as plain text.
  var insertsText = false
  /// The item that the user picked from the system's suggestions.
  var itemId: String?
}

struct SaveLoginRequest: Equatable {
  let website: String
  /// What the system calls the website, if anything.
  let title: String
  let username: String
  let password: String
}

enum ProviderRequest: Equatable {
  case fill(FillRequest)
  case saveLogin(SaveLoginRequest)
  case signIn(SignInRequest)
  case create(CreateRequest)

  var website: String {
    switch self {
    case .fill(let request): return request.website
    case .saveLogin(let request): return request.website
    case .signIn(let request): return request.website
    case .create(let request): return request.website
    }
  }
}

enum ProviderAnswer: Equatable {
  case signedIn(Assertion)
  case created(Registration)
  case login(Login)
  case savedLogin
  case cancelled, failed, noPasskey, excluded
}
