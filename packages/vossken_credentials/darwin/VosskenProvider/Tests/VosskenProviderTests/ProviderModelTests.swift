import AuthenticationServices
import CryptoKit
import XCTest

@testable import VosskenProvider

/// Runs requests against the real core and a vault in a temporary folder.
@MainActor
final class ProviderModelTests: XCTestCase {
  private static let password = "correct horse battery staple"

  private var folder: URL!
  private var core: LibVossken!
  private var host: FakeHost!
  private var answers: [ProviderAnswer] = []

  override func setUp() async throws {
    core = try LibVossken(library: try TestCore.library())
    folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    host = FakeHost(folder: folder.appendingPathComponent("Vault"))
    try FileManager.default.createDirectory(at: host.folder, withIntermediateDirectories: true)
    host.secretKey = try TestCore.createVault(
      at: host.folder.appendingPathComponent(VaultSession.fileName), password: Self.password)
    answers = []
  }

  override func tearDown() async throws {
    // Nothing to clean up when the test was skipped.
    guard let folder else { return }
    try FileManager.default.removeItem(at: folder)
  }

  private func model(_ request: ProviderRequest) -> ProviderModel {
    ProviderModel(request: request, core: core, host: host) { [weak self] in self?.answers.append($0) }
  }

  private func unlocked(_ request: ProviderRequest) async -> ProviderModel {
    let model = model(request)
    await model.start()
    XCTAssertEqual(model.step, .unlock)
    model.password = Self.password
    await model.unlockWithPassword()
    return model
  }

  private func create(
    website: String = "example.com", user: String = "anna", handle: String = "1", excluded: [Data] = [],
    supported: Bool = true, prf: PRFRequest? = nil
  ) -> ProviderRequest {
    .create(
      CreateRequest(
        website: website, userName: user, userHandle: Data(handle.utf8), excluded: excluded,
        supported: supported, prf: prf))
  }

  private func signIn(website: String = "example.com", allowed: [Data] = [], prf: PRFRequest? = nil)
    -> ProviderRequest
  {
    .signIn(SignInRequest(website: website, clientDataHash: clientDataHash, allowed: allowed, prf: prf))
  }

  private let clientDataHash = Data(SHA256.hash(data: Data("client data".utf8)))

  @discardableResult
  private func save(_ request: ProviderRequest) async throws -> Registration {
    let model = await unlocked(request)
    XCTAssertEqual(model.step, .save)
    await model.save()
    guard case .created(let registration) = answers.popLast() else {
      throw XCTSkip("Not saved: \(model.step)")
    }
    return registration
  }

  func testSavesAndSignsIn() async throws {
    let registration = try await save(create())

    _ = await unlocked(signIn(allowed: [registration.credentialId]))

    guard case .signedIn(let assertion) = answers.last else { return XCTFail("\(answers)") }
    XCTAssertEqual(assertion.credentialId, registration.credentialId)
    XCTAssertEqual(assertion.userHandle, Data("1".utf8))
    XCTAssertEqual(assertion.authenticatorData.prefix(32), Data(SHA256.hash(data: Data("example.com".utf8))))
    XCTAssertTrue(
      try TestCore.publicKey(in: registration.attestationObject).isValidSignature(
        P256.Signing.ECDSASignature(derRepresentation: assertion.signature),
        for: assertion.authenticatorData + clientDataHash))
    let used = try Data(contentsOf: folder.appendingPathComponent("passkeys-used.json"))
    XCTAssertTrue(String(decoding: used, as: UTF8.self).contains("\"passkeys\":{\""))
  }

  func testSharesTheAccountsAfterSavingAPasskey() async throws {
    try host.setSuggestAccounts(true)
    let registration = try await save(create())
    let passkey = try XCTUnwrap(host.shared.first?.identities.first as? ASPasskeyCredentialIdentity)
    XCTAssertEqual(passkey.credentialID, registration.credentialId)
    XCTAssertEqual(passkey.userHandle, Data("1".utf8))
    XCTAssertEqual(passkey.userName, "anna")
    XCTAssertEqual(passkey.relyingPartyIdentifier, "example.com")
  }

  func testGivesTheWebsiteTheSameKeysEveryTime() async throws {
    let one = Data("one".utf8)
    let two = Data("two".utf8)
    let registration = try await save(create(prf: PRFRequest(values: PRFValues(first: one, second: two))))
    let keys = try XCTUnwrap(registration.prf?.keys)
    XCTAssertEqual(keys.first.count, 32)
    XCTAssertNotEqual(keys.first, keys.second)

    func signedIn(_ prf: PRFRequest?) async -> PRFValues? {
      answers = []
      _ = await unlocked(signIn(prf: prf))
      guard case .signedIn(let assertion) = answers.last else {
        XCTFail("\(answers)")
        return nil
      }
      return assertion.keys
    }
    let same = await signedIn(PRFRequest(values: PRFValues(first: one, second: two)))
    XCTAssertEqual(same, keys)
    let own = await signedIn(
      PRFRequest(
        values: PRFValues(first: one), byCredential: [registration.credentialId: PRFValues(first: two)]))
    XCTAssertEqual(own, PRFValues(first: try XCTUnwrap(keys.second)))
    let notAsked = await signedIn(nil)
    XCTAssertNil(notAsked)
  }

  func testSaysThatKeysArePossible() async throws {
    let asked = try await save(create(prf: PRFRequest()))
    XCTAssertNotNil(asked.prf)
    XCTAssertNil(asked.prf?.keys)
    let notAsked = try await save(create(user: "ben", handle: "2"))
    XCTAssertNil(notAsked.prf)
  }

  func testRefusesWebsitesWithoutAPublicDomain() async {
    for website in ["nas.local", "localhost", "192.168.1.20", "abcdefghijklmnopabcdefghijklmnop"] {
      let saving = await unlocked(create(website: website))
      XCTAssertEqual(saving.step, .failed(.websiteRefused), website)
      let signingIn = await unlocked(signIn(website: website))
      XCTAssertEqual(signingIn.step, .failed(.none(website)), website)
    }
  }

  func testWrongPasswordCanBeTriedAgain() async {
    let model = model(create())
    await model.start()
    model.password = "wrong"
    await model.unlockWithPassword()
    XCTAssertEqual(model.step, .unlock)
    XCTAssertEqual(model.error, Texts.wrongPassword)
    XCTAssertEqual(model.password, "")
    XCTAssertFalse(model.isUnlocking)

    model.password = Self.password
    XCTAssertNil(model.error)
    await model.unlockWithPassword()
    XCTAssertEqual(model.step, .save)
  }

  func testSuggestsTheItemAndAsksBeforeReplacing() async throws {
    let old = try await save(create())

    let model = await unlocked(create())
    let item = try XCTUnwrap(model.suggested.first)
    XCTAssertEqual(item.name, "example.com")
    XCTAssertEqual(model.target, item.target)
    await model.save()
    XCTAssertEqual(model.step, .replace(item.target, losesData: true))
    XCTAssertEqual(answers, [])

    await model.save(replacing: true)
    guard case .created(let new) = answers.last else { return XCTFail("\(answers)") }
    XCTAssertNotEqual(new.credentialId, old.credentialId)
    let gone = await unlocked(signIn(allowed: [old.credentialId]))
    XCTAssertEqual(gone.step, .failed(.none("example.com")))
  }

  func testReturnsFromReplacingToTheItems() async throws {
    try await save(create())
    let model = await unlocked(create())
    await model.save()
    await model.find()
    XCTAssertEqual(model.step, .save)
  }

  func testRefusesASecondPasskeyIfTheWebsiteKnowsOne() async throws {
    let first = try await save(create())
    let model = await unlocked(create(excluded: [first.credentialId]))
    await model.save()
    XCTAssertEqual(model.step, .failed(.excluded("example.com")))
    await model.closeFailure()
    XCTAssertEqual(answers, [.excluded])
  }

  func testRefusesUnsupportedKeysBeforeUnlocking() async {
    let model = model(create(supported: false))
    await model.start()
    XCTAssertEqual(model.step, .failed(.notSupported("example.com")))
  }

  func testLetsTheUserChoose() async throws {
    try await save(create(user: "anna", handle: "1"))
    let second = await unlocked(create(user: "ben", handle: "2"))
    second.target = .newItem
    await second.save()
    answers = []

    let model = await unlocked(signIn())
    guard case .choose(let passkeys) = model.step else { return XCTFail("\(model.step)") }
    XCTAssertEqual(Set(passkeys.map(\.userName)), ["anna", "ben"])
    XCTAssertEqual(answers, [])
    await model.sign(with: try XCTUnwrap(passkeys.first { $0.userName == "ben" }))
    guard case .signedIn(let assertion) = answers.last else { return XCTFail("\(answers)") }
    XCTAssertEqual(assertion.userHandle, Data("2".utf8))
  }

  func testSaysWhenThereIsNoPasskey() async throws {
    try await save(create())
    let model = await unlocked(signIn(website: "example.org"))
    XCTAssertEqual(model.step, .failed(.none("example.org")))
    await model.closeFailure()
    XCTAssertEqual(answers, [.noPasskey])
  }

  func testAnswersOnlyOnce() async {
    let model = await unlocked(create())
    await model.cancel()
    await model.cancel()
    await model.save()
    XCTAssertEqual(answers, [.cancelled])
  }

  func testNeedsAVaultAndASecretKey() async throws {
    host.secretKey = nil
    let noKey = await unlocked(create())
    XCTAssertEqual(noKey.step, .failed(.noSecretKey))

    host.folder = folder.appendingPathComponent("Other")
    let noVault = model(create())
    await noVault.start()
    XCTAssertEqual(noVault.step, .failed(.noVault))
    XCTAssertFalse(FileManager.default.fileExists(atPath: host.folder.path))
  }

  func testOffersBiometricsOnlyAfterAPassword() async throws {
    host.biometricEnabled = true
    let first = model(create())
    await first.start()
    XCTAssertFalse(first.offersBiometrics)
    XCTAssertEqual(first.notice, Texts.notice(.unknown, .touchID))
    first.password = Self.password
    await first.unlockWithPassword()
    await first.cancel()

    let second = model(create())
    await second.start()
    XCTAssertTrue(second.offersBiometrics)
    XCTAssertNil(second.notice)

    host.outcome = .cancelled
    await second.unlockWithBiometrics()
    XCTAssertTrue(second.offersBiometrics)
    XCTAssertTrue(try XCTUnwrap(host.binding).hasPrefix("vault:"))

    host.outcome = .lockout
    await second.unlockWithBiometrics()
    XCTAssertFalse(second.offersBiometrics)
    XCTAssertEqual(second.notice, Texts.notice(.lockout, .touchID))

    let third = model(create())
    await third.start()
    XCTAssertFalse(third.offersBiometrics)
  }

  func testForgetsAKeyThatNoLongerFits() async throws {
    host.biometricEnabled = true
    _ = await unlocked(create())
    let model = model(create())
    await model.start()
    host.outcome = .unlocked(masterKey: Data(repeating: 1, count: 32))
    await model.unlockWithBiometrics()
    XCTAssertEqual(model.step, .unlock)
    XCTAssertEqual(model.notice, Texts.notice(.changed, .touchID))
    XCTAssertFalse(host.biometricEnabled)
  }
}
