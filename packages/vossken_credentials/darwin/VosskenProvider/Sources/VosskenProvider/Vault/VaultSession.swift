import Foundation

/// This device has no Secret Key that can be read.
struct NoSecretKey: Error {}

/// Where a new passkey or login goes.
enum SaveTarget: Hashable {
  case newItem
  case item(id: String, rev: String)
}

/// A sheet's own use of the vault: it opens and unlocks the vault for one
/// request and locks it at the end, whatever the app itself does. The calls run
/// one after another in the background.
actor VaultSession {
  static let fileName = "vossken.vault"

  private let core: Core
  private let host: CredentialsHost
  private var handle: Int64 = 0
  private var unlocked = false
  private var ended = false

  init(core: Core, host: CredentialsHost) {
    self.core = core
    self.host = host
  }

  /// Opens the vault. Returns what the key for biometric unlock is bound to; the
  /// app uses the same text.
  func open() throws -> String {
    guard !ended else { throw CoreFailure(code: CoreFailure.locked) }
    let file = try host.vaultDirectory().appendingPathComponent(Self.fileName)
    // The core would create a missing file.
    guard FileManager.default.fileExists(atPath: file.path) else {
      throw CoreFailure(code: CoreFailure.notFound)
    }
    if handle == 0 {
      handle = Int64(try JSONReader(core.open(path: file.path)).int("handle"))
    }
    let status = try JSONReader(core.status(handle))
    return "vault:\(try status.string("vaultId"))|bio-unlock|\(try status.string("deviceId"))|v1"
  }

  // Biometrics, by the same rules as in the app

  func biometricGate() throws -> BiometricGate {
    let answer = try JSONReader(rules("gate", available: host.biometricsAvailable))
    switch try answer.string("gate") {
    case "ready": return .ready
    case "password": return .password(BiometricReason(rawValue: try answer.string("reason")))
    default: return .off
    }
  }

  func noteLockout() { note("lockout") }

  func noteBiometricsChanged() {
    host.deleteBiometricKey()
    note("changed")
  }

  /// Without the note the rules ask for the master password.
  private func note(_ op: String) { _ = try? rules(op, available: false) }

  private func rules(_ op: String, available: Bool) throws -> Data {
    try core.biometricRules(
      json([
        "op": op, "statePath": deviceFile("biometric.json"), "enabled": host.biometricEnabled,
        "available": available, "bootMs": host.bootTimeMillis(),
        "nowMs": Int64(Date().timeIntervalSince1970 * 1000),
      ]))
  }

  /// Files that never leave this device are next to the vault's folder.
  private func deviceFile(_ name: String) throws -> String {
    try host.vaultDirectory().deletingLastPathComponent().appendingPathComponent(name).path
  }

  // Unlocking

  func unlock(password: Data) throws {
    try core.unlock(openHandle(), password: password, secretKey: secretKey())
    unlocked = true
    note("passwordUnlock")
  }

  func unlock(masterKey: Data) throws {
    try core.unlock(openHandle(), masterKey: masterKey, secretKey: secretKey())
    unlocked = true
  }

  private func openHandle() throws -> Int64 {
    guard handle != 0, !ended else { throw CoreFailure(code: CoreFailure.locked) }
    return handle
  }

  private func secretKey() throws -> Data {
    guard let key = try? host.readSecretKey() else { throw NoSecretKey() }
    return key
  }

  // Logins

  func login(_ itemId: String, website: String, wantsCode: Bool, anyway: Bool) throws -> (ResultStatus, Login?) {
    let answer = try JSONReader(
      call(.fill, website, ["itemId": itemId, "wantTotp": wantsCode, "fillAnyway": anyway]))
    let status = ResultStatus(try answer.string("status"))
    guard status == .ok else { return (status, nil) }
    return (
      status,
      Login(
        username: try answer.stringOrEmpty("username"), password: try answer.stringOrEmpty("password"),
        code: try answer.stringOrEmpty("totp"))
    )
  }

  func saveMatches(_ request: SaveLoginRequest, username: String) throws -> SaveMatches {
    let data = try call(.saveMatches, request.website, ["username": username, "password": request.password])
    let (status, items) = try VaultItem.list(data)
    let replaces = status == .update && ((try? JSONReader(data).bool("replaces")) ?? false)
    return SaveMatches(status: status, items: items, replaces: replaces)
  }

  /// [name] is for a new item.
  func save(_ request: SaveLoginRequest, username: String, name: String, in target: SaveTarget) throws
    -> ResultStatus
  {
    var body: [String: Any] = ["username": username, "password": request.password]
    switch target {
    case .newItem: body["newItemName"] = name
    case .item(let id, let rev):
      body["itemId"] = id
      body["rev"] = rev
    }
    return ResultStatus(try JSONReader(call(.save, request.website, body)).string("status"))
  }

  // Passkeys

  func items(website: String) throws -> (ResultStatus, [VaultItem]) {
    try VaultItem.list(call(.candidates, website, [:]))
  }

  func passkeys(for request: SignInRequest) throws -> (ResultStatus, [VaultPasskey]) {
    try VaultPasskey.list(call(.listPasskeys, request.website, signIn(request)))
  }

  func sign(_ request: SignInRequest, with passkey: VaultPasskey) throws -> (ResultStatus, Assertion?) {
    var body = signIn(request)
    body["itemId"] = passkey.itemId
    body["fieldId"] = passkey.fieldId
    body["clientDataHash"] = request.clientDataHash.base64url
    body["prf"] = request.prf?.json
    let answer = try JSONReader(call(.getPasskey, request.website, body))
    let status = ResultStatus(try answer.string("status"))
    guard status == .ok else { return (status, nil) }
    return (
      status,
      Assertion(
        credentialId: try answer.base64url("credentialId"), userHandle: try answer.base64url("userHandle"),
        authenticatorData: try answer.base64url("authenticatorData"),
        signature: try answer.base64url("signature"), keys: try PRFAnswer(answer)?.keys)
    )
  }

  func create(_ request: CreateRequest, in target: SaveTarget, replace: Bool) throws -> CreateResult {
    var body: [String: Any] = [
      "rpId": request.website, "userHandle": request.userHandle.base64url, "userName": request.userName,
      "exclude": request.excluded.map(\.base64url), "replace": replace,
    ]
    body["prf"] = request.prf?.json
    switch target {
    case .newItem: body["newItemName"] = request.website
    case .item(let id, let rev):
      body["itemId"] = id
      body["rev"] = rev
    }
    let answer = try JSONReader(call(.createPasskey, request.website, body))
    let status = ResultStatus(try answer.string("status"))
    guard status == .ok else {
      return CreateResult(status: status, losesData: try answer.boolIfPresent("hasPrf") ?? false)
    }
    return CreateResult(
      status: status,
      registration: Registration(
        credentialId: try answer.base64url("credentialId"),
        attestationObject: try answer.base64url("attestationObject"), prf: try PRFAnswer(answer)))
  }

  /// Keeps the system's list of accounts current after a save, if the user turned
  /// it on. The app does the same after unlocking, so a failure doesn't matter.
  func shareAccounts() async {
    guard unlocked, let settings = try? deviceFile("settings.json"),
      AccountList.isOn(settings: URL(fileURLWithPath: settings)),
      let data = try? core.identities(openHandle()),
      let accounts = try? JSONDecoder().decode(AccountList.self, from: data)
    else { return }
    await host.shareAccounts(accounts)
  }

  private func signIn(_ request: SignInRequest) -> [String: Any] {
    ["rpId": request.website, "allow": request.allowed.map(\.base64url)]
  }

  /// The system has already checked that the app or page belongs to the website.
  /// It is empty if the system didn't name one.
  private func call(_ function: CoreRequest, _ website: String, _ body: [String: Any]) throws -> Data {
    guard unlocked else { throw CoreFailure(code: CoreFailure.locked) }
    var request = body
    request["caller"] = ["kind": "os", "domain": website]
    return try core.call(
      function, openHandle(),
      json(["lastUsed": deviceFile("passkeys-used.json"), "request": request]))
  }

  private func json(_ object: [String: Any]) throws -> Data {
    try JSONSerialization.data(withJSONObject: object)
  }

  func end() {
    guard !ended else { return }
    ended = true
    unlocked = false
    guard handle != 0 else { return }
    core.lock(handle)
    core.close(handle)
    handle = 0
  }
}
