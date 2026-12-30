import AuthenticationServices
import CryptoKit

extension PRFValues {
  var json: [String: Any] {
    var json = ["first": first.base64url]
    json["second"] = second?.base64url
    return json
  }

  @available(iOS 18.0, macOS 15.0, *)
  init(_ values: ASAuthorizationPublicKeyCredentialPRFAssertionInput.InputValues) {
    self.init(first: values.saltInput1, second: values.saltInput2)
  }
}

extension PRFRequest {
  /// What the core expects. It hashes the values itself.
  var json: [String: Any] {
    var json: [String: Any] = [:]
    json["eval"] = values?.json
    if !byCredential.isEmpty {
      json["evalByCredential"] = Dictionary(uniqueKeysWithValues: byCredential.map { ($0.base64url, $1.json) })
    }
    return json
  }

  @available(iOS 18.0, macOS 15.0, *)
  init(_ input: ASAuthorizationPublicKeyCredentialPRFAssertionInput) {
    self.init(
      values: input.inputValues.map(PRFValues.init),
      byCredential: (input.perCredentialInputValues ?? [:]).mapValues(PRFValues.init))
  }

  @available(iOS 18.0, macOS 15.0, *)
  init(_ input: ASAuthorizationPublicKeyCredentialPRFRegistrationInput) {
    self.init(values: input.inputValues.map(PRFValues.init))
  }
}

@available(iOS 18.0, macOS 15.0, *)
extension Assertion {
  var extensionOutput: ASPasskeyAssertionCredentialExtensionOutput? {
    keys.map {
      ASPasskeyAssertionCredentialExtensionOutput(
        prf: .init(first: SymmetricKey(data: $0.first), second: $0.second.map { SymmetricKey(data: $0) }))
    }
  }
}

@available(iOS 18.0, macOS 15.0, *)
extension Registration {
  var extensionOutput: ASPasskeyRegistrationCredentialExtensionOutput? {
    prf.map {
      ASPasskeyRegistrationCredentialExtensionOutput(
        prf: $0.keys.map {
          .init(first: SymmetricKey(data: $0.first), second: $0.second.map { SymmetricKey(data: $0) })
        } ?? .supported)
    }
  }
}
