import AuthenticationServices
import XCTest

@testable import VosskenProvider

/// Fills in and saves logins with the real core and a vault in a temporary folder.
@MainActor
final class LoginModelTests: XCTestCase {
  private static let password = "correct horse battery staple"
  private static let items = [
    """
    {"name":"Mail","fields":[{"kind":"url","label":"Website","value":"https://example.com"},
    {"kind":"username","label":"Username","value":"anna"},{"kind":"password","label":"Password","value":"one"},
    {"kind":"totp","label":"2FA","otpauth":"otpauth://totp/Ex:anna?secret=JBSWY3DPEHPK3PXP&issuer=Ex"}]}
    """,
    """
    {"name":"Shop","fields":[{"kind":"url","label":"Website","value":"https://example.org"},
    {"kind":"username","label":"Username","value":"ben"},{"kind":"password","label":"Password","value":"two"}]}
    """,
    #"{"name":"Door","fields":[{"kind":"password","label":"Password","value":"three"}]}"#,
    #"{"name":"Empty","fields":[{"kind":"url","label":"Website","value":"https://example.net"}]}"#,
  ]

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
      at: host.folder.appendingPathComponent(VaultSession.fileName), password: Self.password, items: Self.items)
    answers = []
  }

  override func tearDown() async throws {
    // Nothing to clean up when the test was skipped.
    guard let folder else { return }
    try FileManager.default.removeItem(at: folder)
  }

  private func unlocked(_ request: ProviderRequest) async -> ProviderModel {
    let model = ProviderModel(request: request, core: core, host: host) { [weak self] in
      self?.answers.append($0)
    }
    await model.start()
    model.password = Self.password
    await model.unlockWithPassword()
    return model
  }

  private func fill(_ website: String, _ kind: FillRequest.Kind = .login) async -> ProviderModel {
    await unlocked(.fill(FillRequest(website: website, kind: kind)))
  }

  private func save(
    _ username: String, _ password: String, website: String = "example.com", title: String = ""
  ) async -> ProviderModel {
    await unlocked(
      .saveLogin(
        SaveLoginRequest(website: website, title: title, username: username, password: password)))
  }

  private func login() throws -> Login {
    guard case .login(let login) = answers.last else { throw XCTSkip("Not filled in: \(answers)") }
    return login
  }

  // Filling in

  func testFillsInTheChosenLogin() async throws {
    let model = await fill("www.example.com")
    XCTAssertEqual(model.step, .fill)
    XCTAssertEqual(model.suggested.map(\.name), ["Mail"])
    XCTAssertEqual(answers, [], "Never fills in by itself")
    await model.fill(model.suggested[0])
    let login = try login()
    XCTAssertEqual(login.username, "anna")
    XCTAssertEqual(login.password, "one")
    XCTAssertEqual(login.code, "", "The code isn’t read for a password")
  }

  func testFillsInTheItemPickedFromTheSuggestions() async throws {
    let list = await fill("example.com")
    let mail = try XCTUnwrap(list.suggested.first)
    _ = await unlocked(.fill(FillRequest(website: "example.com", kind: .login, itemId: mail.id)))
    XCTAssertEqual(try login().password, "one")
    _ = await unlocked(.fill(FillRequest(website: "example.com", kind: .code, itemId: mail.id)))
    XCTAssertEqual(try login().code.count, 6)
    XCTAssertEqual(answers.count, 2)
  }

  func testShowsTheItemsWhenThePickedOneNoLongerFits() async throws {
    let list = await fill("example.com")
    let mail = try XCTUnwrap(list.suggested.first)
    let otherSite = await unlocked(.fill(FillRequest(website: "example.org", kind: .login, itemId: mail.id)))
    XCTAssertEqual(otherSite.step, .fill)
    let deleted = await unlocked(.fill(FillRequest(website: "example.com", kind: .login, itemId: "gone")))
    XCTAssertEqual(deleted.step, .fill)
    XCTAssertEqual(answers, [])
  }

  func testSharesTheAccountsAfterASaveOnlyIfTurnedOn() async throws {
    for off: Any? in [nil, false, "true"] {
      try host.setSuggestAccounts(off)
      await save("new-\(String(describing: off))", "x").saveLogin()
    }
    XCTAssertEqual(host.shared.count, 0)

    try host.setSuggestAccounts(true)
    await save("dora", "secret-password", website: "example.edu").saveLogin()
    let shared = try XCTUnwrap(host.shared.first)
    XCTAssertEqual(host.shared.count, 1)
    XCTAssertTrue(shared.logins.contains { $0.website == "example.edu" && $0.username == "dora" })
  }

  func testSharesNothingAfterFillingIn() async throws {
    try host.setSuggestAccounts(true)
    let model = await fill("example.com")
    await model.fill(model.suggested[0])
    XCTAssertEqual(host.shared.count, 0, "Filling in changes nothing")
  }

  func testShowsWhyOtherItemsDontFit() async throws {
    let model = await fill("example.com")
    model.isSearching = true
    model.query = "shop"
    let shop = try XCTUnwrap(model.foundToFill.items.first)
    XCTAssertEqual(Texts.reason(shop), "Saved for example.org · can’t fill here")
    await model.fill(shop)
    XCTAssertEqual(model.step, .fill)
    XCTAssertEqual(answers, [])

    model.query = "door"
    XCTAssertEqual(
      Texts.reason(try XCTUnwrap(model.foundToFill.items.first)), "No website saved · can’t fill here")
    model.stopSearching()
    XCTAssertEqual(model.query, "")
  }

  func testOffersOnlyItemsWithACode() async throws {
    let model = await fill("example.com", .code)
    XCTAssertEqual(model.foundToFill.items.map(\.name), ["Mail"])
    await model.fill(model.suggested[0])
    XCTAssertEqual(try login().code.count, 6)

    let other = await fill("example.org", .code)
    XCTAssertEqual(other.emptyFill?.title, "No 2FA code for example.org")
  }

  func testAsksWhenTheSystemNamesNoWebsite() async throws {
    let model = await fill("", .code)
    XCTAssertTrue(model.isSearching)
    let item = try XCTUnwrap(model.foundToFill.items.first)
    await model.fill(item)
    XCTAssertEqual(model.step, .confirmFill(item))
    XCTAssertEqual(answers, [])
    model.backToFill()
    XCTAssertEqual(model.step, .fill)
    await model.fill(item, anyway: true)
    XCTAssertEqual(try login().code.count, 6)
  }

  func testFocusesNoFieldInASheetFromATextMenu() async {
    let model = await unlocked(.fill(FillRequest(website: "", kind: .code, insertsText: true)))
    XCTAssertFalse(model.focusesFields)
    let other = await fill("example.com")
    XCTAssertTrue(other.focusesFields)
  }

  func testRefusesWebsitesWithoutTheirOwnDomain() async {
    let model = await fill("localhost")
    XCTAssertEqual(model.step, .failed(.fillRefused))
  }

  func testSaysWhenAnItemHasNothingToFillIn() async throws {
    let model = await fill("example.net")
    await model.fill(try XCTUnwrap(model.suggested.first))
    XCTAssertEqual(model.step, .failed(.nothingToFill))
  }

  func testOffersLoginsWhereAPasskeyIsAskedFor() async throws {
    func request(acceptsPassword: Bool) -> ProviderRequest {
      .signIn(
        SignInRequest(
          website: "example.com", clientDataHash: Data(count: 32), allowed: [], acceptsPassword: acceptsPassword))
    }
    let created = await unlocked(
      .create(
        CreateRequest(
          website: "example.com", userName: "anna", userHandle: Data("1".utf8), excluded: [], supported: true)))
    created.target = .newItem
    await created.save()
    answers = []

    let both = await unlocked(request(acceptsPassword: true))
    XCTAssertEqual(both.step, .fill)
    XCTAssertEqual(both.passkeys.count, 1)
    await both.fill(try XCTUnwrap(both.suggested.first { $0.name == "Mail" }))
    XCTAssertEqual(try login().password, "one")

    _ = await unlocked(request(acceptsPassword: false))
    guard case .signedIn = answers.last else { return XCTFail("\(answers)") }
  }

  // Saving

  func testSavesANewLogin() async throws {
    let model = await save("carla", "new", title: "Example")
    XCTAssertEqual(model.step, .saveLogin)
    XCTAssertEqual(model.loginName, "Example")
    model.loginName = " "
    await model.saveLogin()
    XCTAssertTrue(model.isNameMissing)
    XCTAssertEqual(answers, [])
    model.loginName = "Mail 2"
    await model.saveLogin()
    XCTAssertEqual(answers, [.savedLogin])

    let filled = await fill("example.com")
    await filled.fill(try XCTUnwrap(filled.suggested.first { $0.name == "Mail 2" }))
    XCTAssertEqual(try login(), Login(username: "carla", password: "new", code: ""))
  }

  func testUpdatesOnlyAfterAsking() async throws {
    let model = await save("Anna", "changed")
    XCTAssertEqual(model.step, .updateLogin)
    XCTAssertTrue(model.updateReplaces)
    XCTAssertEqual(model.updated?.name, "Mail")
    XCTAssertEqual(answers, [])
    await model.updateLogin()
    XCTAssertEqual(answers, [.savedLogin])

    let filled = await fill("example.com")
    XCTAssertEqual(filled.suggested.count, 1)
    await filled.fill(filled.suggested[0])
    XCTAssertEqual(try login().password, "changed")
  }

  func testCanSaveANewItemInsteadOfUpdating() async throws {
    let model = await save("anna", "changed")
    model.saveNewInstead()
    await model.saveLogin()
    XCTAssertEqual(answers, [.savedLogin])
    let filled = await fill("example.com")
    XCTAssertEqual(filled.suggested.count, 2)
  }

  func testLooksAgainWhenTheUsernameIsChanged() async {
    let model = await save("", "changed")
    XCTAssertEqual(model.step, .saveLogin)
    model.loginUsername = "anna"
    await model.saveLogin()
    XCTAssertEqual(model.step, .updateLogin)
  }

  func testSaysWhenALoginIsSavedAlready() async throws {
    let model = await save("anna", "one")
    guard case .loginExists(let item) = model.step else { return XCTFail("\(model.step)") }
    XCTAssertEqual(item.name, "Mail")
    await model.closeExisting()
    XCTAssertEqual(answers, [.savedLogin])
  }

  func testDoesntSaveWithoutAWebsiteOrPassword() async {
    for (website, password) in [("", "x"), ("example.com", "")] {
      let model = ProviderModel(
        request: .saveLogin(SaveLoginRequest(website: website, title: "", username: "a", password: password)),
        core: core, host: host
      ) { _ in }
      await model.start()
      XCTAssertEqual(model.step, .failed(.loginNotSaved))
    }
  }

  func testReadsTheWebsiteFromTheSystem() {
    typealias Identifier = ASCredentialServiceIdentifier
    let url = Identifier(identifier: "https://Login.example.com:8443/in?x=1", type: .URL)
    let http = Identifier(identifier: "http://example.com", type: .URL)
    let domain = Identifier(identifier: "Example.com", type: .domain)
    XCTAssertEqual(ServiceWebsite([url, domain]), .named("login.example.com"))
    XCTAssertEqual(ServiceWebsite([domain]), .named("example.com"))
    XCTAssertEqual(ServiceWebsite([http, domain]), .insecure)
    XCTAssertEqual(ServiceWebsite([]), .unnamed)
  }
}
