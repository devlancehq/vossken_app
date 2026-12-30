import Foundation

/// One request from start to answer. Leaving the sheet cancels it, and its end
/// locks the vault.
@MainActor
final class ProviderModel: ObservableObject {
  enum Step: Equatable {
    case working, unlock, save, replace(SaveTarget, losesData: Bool), choose([VaultPasskey])
    /// The logins to fill in, or passkeys and logins.
    case fill
    /// The system didn't say who asks, so the user decides.
    case confirmFill(VaultItem)
    case saveLogin, updateLogin, loginExists(VaultItem)
    case failed(FailureText)
  }

  static let maxRows = 50

  let request: ProviderRequest
  let biometricKind: BiometricKind

  @Published private(set) var step = Step.working

  // Unlocking
  @Published var password = "" {
    didSet { if !password.isEmpty { error = nil } }
  }
  @Published private(set) var error: String?
  @Published private(set) var notice: String?
  @Published private(set) var offersBiometrics = false
  @Published private(set) var isUnlocking = false

  // Filling in
  @Published private(set) var passkeys: [VaultPasskey] = []

  // Saving a login
  @Published var loginName = "" {
    didSet { if !loginName.isEmpty { isNameMissing = false } }
  }
  @Published var loginUsername = ""
  @Published private(set) var isNameMissing = false
  @Published private(set) var updates: [VaultItem] = []
  @Published private(set) var updateReplaces = false
  @Published var updated: VaultItem?
  /// The username that the vault was searched for.
  private var searchedUsername = ""

  // Saving a passkey, or the items to fill in
  @Published private(set) var suggested: [VaultItem] = []
  @Published private(set) var others: [VaultItem] = []
  @Published var target = SaveTarget.newItem
  @Published var isSearching = false
  @Published var query = ""

  private let host: CredentialsHost?
  private let session: VaultSession?
  private let answer: (ProviderAnswer) -> Void
  private var binding = ""
  private var answered = false
  /// What closing a failure tells the system.
  private var failure = ProviderAnswer.failed

  init(
    request: ProviderRequest, core: Core?, host: CredentialsHost?,
    answer: @escaping (ProviderAnswer) -> Void
  ) {
    self.request = request
    self.host = host
    self.answer = answer
    biometricKind = host?.biometricKind ?? .none
    if let core, let host { session = VaultSession(core: core, host: host) } else { session = nil }
  }

  var website: String { request.website }

  /// The items below the search field, and whether there are more.
  var found: (items: [VaultItem], more: Bool) { search(others) }

  /// The same for filling in, where the search goes through all items.
  var foundToFill: (items: [VaultItem], more: Bool) { search(suggested + others) }

  private func search(_ items: [VaultItem]) -> (items: [VaultItem], more: Bool) {
    let all = ItemTexts.search(items, query)
    return (Array(all.prefix(Self.maxRows)), all.count > Self.maxRows)
  }

  var hasItemsToFill: Bool { !suggested.isEmpty || !others.isEmpty }

  /// Whether a field may take the focus by itself. In a sheet from a text field's
  /// menu, a hardware keyboard keeps typing into the website until the user taps
  /// the sheet, so a focused field would leak the master password.
  var focusesFields: Bool {
    if case .fill(let request) = request { return !request.insertsText }
    return true
  }

  var wantsCode: Bool {
    if case .fill(let request) = request { return request.kind == .code }
    return false
  }

  func start() async {
    if case .create(let request) = request, !request.supported {
      return fail(.notSupported(website))
    }
    if case .saveLogin(let request) = request, request.website.isEmpty || request.password.isEmpty {
      return fail(.loginNotSaved)
    }
    await run { session in
      self.binding = try await session.open()
      let gate = try await session.biometricGate()
      self.offersBiometrics = gate == .ready
      if case .password(let reason?) = gate { self.notice = Texts.notice(reason, self.biometricKind) }
      self.step = .unlock
    }
  }

  /// Runs calls, then shows what went wrong if one fails.
  private func run(_ body: (VaultSession) async throws -> Void) async {
    guard !answered else { return }
    guard let session else { return fail(.failed) }
    do {
      try await body(session)
    } catch is NoSecretKey {
      fail(.noSecretKey)
    } catch let error as CoreFailure where error.code == CoreFailure.conflict {
      fail(.changed)
    } catch let error as CoreFailure where error.code == CoreFailure.notFound && binding.isEmpty {
      fail(.noVault)
    } catch {
      fail(.failed)
    }
  }

  /// Ends the request before the vault is opened.
  func refuse(_ text: FailureText) { fail(text) }

  private func fail(_ text: FailureText, _ failure: ProviderAnswer = .failed) {
    self.failure = failure
    step = .failed(text)
  }

  // Unlocking

  func unlockWithPassword() async {
    guard !password.isEmpty, !isUnlocking else { return }
    var typed = Data(password.utf8)
    defer { typed.resetBytes(in: 0..<typed.count) }
    password = ""
    error = nil
    isUnlocking = true
    await run { session in
      do {
        try await session.unlock(password: typed)
        await self.find()
      } catch let error as CoreFailure where error.code == CoreFailure.wrongPassword {
        self.error = Texts.wrongPassword
      }
    }
    isUnlocking = false
  }

  func unlockWithBiometrics() async {
    guard let host, !isUnlocking else { return }
    isUnlocking = true
    error = nil
    let outcome = await host.unlockWithBiometrics(
      binding: binding, reason: Texts.unlockReason(request), cancel: Texts.usePassword)
    await run { session in
      switch outcome {
      case .unlocked(var masterKey):
        defer { masterKey.resetBytes(in: 0..<masterKey.count) }
        do {
          try await session.unlock(masterKey: masterKey)
          await self.find()
        } catch let error as CoreFailure where error.code == CoreFailure.wrongPassword {
          await self.biometricsChanged(session)
        }
      case .changed: await self.biometricsChanged(session)
      case .lockout:
        self.askForPassword(.lockout)
        await session.noteLockout()
      case .failed: self.error = Texts.notConfirmed
      case .cancelled: break
      }
    }
    isUnlocking = false
  }

  private func biometricsChanged(_ session: VaultSession) async {
    askForPassword(.changed)
    await session.noteBiometricsChanged()
  }

  private func askForPassword(_ reason: BiometricReason) {
    offersBiometrics = false
    notice = Texts.notice(reason, biometricKind)
  }

  // After unlocking

  func find() async {
    await run { session in
      switch self.request {
      case .fill(let request):
        guard try await self.loadItems(session) else { return self.fail(.fillRefused) }
        // The user has chosen already, unless the item changed in the meantime.
        if let picked = self.suggested.first(where: { $0.id == request.itemId }) {
          return await self.fill(picked)
        }
        self.isSearching = self.website.isEmpty
        self.step = .fill
      case .saveLogin(let request):
        self.loginName = request.title.isEmpty ? request.website : request.title
        self.loginUsername = request.username
        await self.findLogin(request, username: request.username.trimmed) { self.step = .saveLogin }
      case .signIn(let request):
        let (status, passkeys) = try await session.passkeys(for: request)
        // Passkeys are never saved for a website that the core refuses.
        guard status == .ok else { return self.fail(.none(self.website), .noPasskey) }
        // A single passkey is only used at once if there is nothing to choose.
        if request.acceptsPassword, try await self.loadItems(session),
          passkeys.isEmpty || !self.suggested.isEmpty
        {
          self.passkeys = passkeys
          self.step = .fill
          return
        }
        switch passkeys.count {
        case 0: self.fail(.none(self.website), .noPasskey)
        case 1: await self.sign(with: passkeys[0])
        default: self.step = .choose(passkeys)
        }
      case .create:
        guard try await self.loadItems(session) else { return self.fail(.websiteRefused) }
        self.target = self.suggested.first.map { .item(id: $0.id, rev: $0.rev) } ?? .newItem
        self.step = .save
      }
    }
  }

  /// False if the core refuses the website.
  private func loadItems(_ session: VaultSession) async throws -> Bool {
    let (status, all) = try await session.items(website: website)
    guard status == .ok else { return false }
    let items = wantsCode ? all.filter(\.hasCode) : all
    suggested = items.filter(\.matches)
    others = items.filter { !$0.matches }
    isSearching = false
    query = ""
    return true
  }

  // Filling in

  func stopSearching() {
    query = ""
    isSearching = false
  }

  func fill(_ item: VaultItem, anyway: Bool = false) async {
    guard step != .working, item.reason.isEmpty else { return }
    step = .working
    await run { session in
      let (status, login) = try await session.login(
        item.id, website: self.website, wantsCode: self.wantsCode, anyway: anyway)
      switch (status, login) {
      case (.ok, let login?):
        if (self.wantsCode ? login.code : login.password).isEmpty { return self.fail(.nothingToFill) }
        await self.finish(.login(login))
      case (.notVerified, _): self.step = .confirmFill(item)
      default: self.fail(.fillRefused)
      }
    }
  }

  func backToFill() { step = .fill }

  // Saving a login

  private func findLogin(
    _ request: SaveLoginRequest, username: String, ifNew: () async -> Void
  ) async {
    searchedUsername = username
    await run { session in
      let found = try await session.saveMatches(request, username: username)
      switch (found.status, found.items.first) {
      case (.new, _): await ifNew()
      case (.exists, let item?): self.step = .loginExists(item)
      case (.update, .some):
        self.updates = found.items
        self.updateReplaces = found.replaces
        self.updated = found.items.count == 1 ? found.items[0] : nil
        self.step = .updateLogin
      default: self.fail(.loginNotSaved)
      }
    }
  }

  func saveNewInstead() { step = .saveLogin }

  func saveLogin() async {
    guard case .saveLogin(let request) = request, step == .saveLogin else { return }
    let name = loginName.trimmed
    let username = loginUsername.trimmed
    guard !name.isEmpty else {
      isNameMissing = true
      return
    }
    step = .working
    let store = { await self.store(request, username: username, name: name, in: .newItem) }
    // Another username can belong to a login that is saved already.
    if username == searchedUsername { await store() } else {
      await findLogin(request, username: username, ifNew: store)
    }
  }

  func updateLogin() async {
    guard case .saveLogin(let request) = request, step == .updateLogin, let updated else { return }
    step = .working
    await store(request, username: searchedUsername, name: "", in: updated.target)
  }

  private func store(_ request: SaveLoginRequest, username: String, name: String, in target: SaveTarget) async {
    await run { session in
      let status = try await session.save(request, username: username, name: name, in: target)
      guard status == .ok else { return self.fail(.loginNotSaved) }
      await session.shareAccounts()
      await self.finish(.savedLogin)
    }
  }

  func closeExisting() async { await finish(.savedLogin) }

  // Passkeys

  func sign(with passkey: VaultPasskey) async {
    guard case .signIn(let request) = request else { return }
    step = .working
    await run { session in
      let (status, assertion) = try await session.sign(request, with: passkey)
      switch (status, assertion) {
      case (.ok, let assertion?): await self.finish(.signedIn(assertion))
      case (.noCredential, _): self.fail(.none(self.website), .noPasskey)
      default: self.fail(.failed)
      }
    }
  }

  func save(replacing: Bool = false) async {
    guard case .create(let request) = request, step != .working else { return }
    let target = target
    step = .working
    await run { session in
      let result = try await session.create(request, in: target, replace: replacing)
      switch (result.status, result.registration) {
      case (.ok, let registration?):
        await session.shareAccounts()
        await self.finish(.created(registration))
      case (.exists, _): self.step = .replace(target, losesData: result.losesData)
      case (.excluded, _): self.fail(.excluded(self.website), .excluded)
      case (.notSupported, _): self.fail(.notSupported(self.website))
      default: self.fail(.websiteRefused)
      }
    }
  }

  // Answers. Only the first one counts.

  func cancel() async { await finish(.cancelled) }

  func closeFailure() async { await finish(failure) }

  /// The vault is locked before the system gets the answer.
  private func finish(_ answer: ProviderAnswer) async {
    guard !answered else { return }
    answered = true
    password = ""
    await session?.end()
    self.answer(answer)
  }
}

extension String {
  fileprivate var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
