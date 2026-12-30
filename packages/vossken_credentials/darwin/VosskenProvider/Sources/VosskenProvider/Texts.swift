import Foundation

#if os(iOS)
  import UIKit
#endif

/// The sheets' texts.
enum Texts {
  static let appName = "Vossken"

  static var device: String {
    #if os(iOS)
      return UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
    #else
      return "Mac"
    #endif
  }

  static let unlockTitle = "Unlock Vossken"
  static let password = "Master password"
  static let unlock = "Unlock"
  static let unlocking = "Unlocking…"
  static let usePassword = "Use master password"
  static let wrongPassword = "This master password doesn’t open your vault. Try again."
  static let notConfirmed = "Your identity couldn’t be confirmed. Try again."

  static func unlockReason(_ request: ProviderRequest) -> String {
    switch request {
    case .fill(let request):
      let what = request.kind == .code ? "2FA code" : "login"
      return request.website.isEmpty
        ? "Unlock your vault to fill in a \(what)."
        : "Unlock your vault to fill in your \(what) for \(request.website)."
    case .saveLogin(let request): return "Unlock your vault to save your login for \(request.website)."
    case .signIn(let request) where request.acceptsPassword:
      return "Unlock your vault to sign in to \(request.website)."
    case .signIn(let request): return "Unlock your vault to sign in to \(request.website) with your passkey."
    case .create(let request): return "Unlock your vault to save the passkey for \(request.website)."
    }
  }

  static func biometrics(_ kind: BiometricKind) -> String {
    switch kind {
    case .faceID: return "Face ID"
    case .touchID: return "Touch ID"
    case .opticID: return "Optic ID"
    case .none: return "biometrics"
    }
  }

  static func unlockWith(_ kind: BiometricKind) -> String { "Unlock with \(biometrics(kind))" }

  static func notice(_ reason: BiometricReason, _ kind: BiometricKind) -> String {
    let works = kind == .none ? "biometrics work" : "\(biometrics(kind)) works"
    switch reason {
    case .restart: return "Your \(device) restarted. Enter your master password once, then \(works) again."
    case .fourteenDays:
      return "Vossken asks for your master password every 14 days. Enter it once, then \(works) again."
    case .lockout: return "Too many failed tries. Enter your master password once, then \(works) again."
    case .unknown: return "Enter your master password once, then \(works) again."
    case .changed:
      return
        "\(biometrics(kind).capitalizedFirst) changed on this \(device). Enter your master password, then turn it on again in Vossken’s settings."
    }
  }

  static let saveTitle = "Save passkey"
  static let saveTo = "Save to"
  static let suggested = "Suggested"
  static let newItem = "New item"
  static func newItemText(_ website: String) -> String { "“\(website)” at the top level of your vault" }
  static let otherItem = "Choose another item"
  static let saveNote = "The passkey is stored encrypted in your vault."
  static let save = "Save"
  static let search = "Search"
  static let searchNone = "No items found"
  static let searchMore = "Search to see more items"

  static let replaceTitle = "Replace the passkey?"
  static func replaceText(_ website: String, losesData: Bool) -> String {
    let text =
      "This item already has a passkey for this account on \(website). If you replace it, the old one no longer works."
    guard losesData else { return text }
    return text + "\n\nIf \(website) uses the old one to encrypt your data, you can’t open that data any more."
  }
  static let replace = "Replace"

  static let chooseTitle = "Choose a passkey"
  static func chooseText(_ website: String) -> String { "For \(website)" }

  static let fillTitle = "Fill from Vossken"
  static let codeTitle = "Fill in a 2FA code"
  static let passkeys = "Passkeys"
  static let logins = "Logins"
  static let codes = "2FA codes"
  static let searchAll = "Search all items"
  static let fillNote = "Vossken never fills in anything by itself. You choose each time."
  static func fillText(_ website: String) -> String {
    website.isEmpty ? "Your \(device) didn’t say which website or app asks." : "For \(website)"
  }

  static func noneTitle(_ website: String, code: Bool) -> String {
    code ? "No 2FA code for \(website)" : "No logins for \(website)"
  }
  static let noneText = "Search all items, or add this website to a login in Vossken."
  static func emptyTitle(code: Bool) -> String { code ? "No 2FA codes yet" : "No logins yet" }
  static func emptyText(code: Bool) -> String {
    code
      ? "Add a 2FA code to a login in Vossken first. Then you can fill it in here."
      : "Add your logins in Vossken first. Then you can fill them in here."
  }

  /// Why an item can't be used here.
  static func reason(_ item: VaultItem) -> String {
    if item.reason == "noWebsite" { return "No website saved · can’t fill here" }
    return item.website.isEmpty
      ? "Saved for another website · can’t fill here" : "Saved for \(item.website) · can’t fill here"
  }

  static func confirmTitle(_ item: VaultItem) -> String { "Fill in “\(item.name)” here?" }
  static func confirmText(_ item: VaultItem) -> String {
    let saved = item.website.isEmpty ? "" : " This item is saved for \(item.website)."
    return
      "Your \(device) didn’t tell Vossken which website or app asks, so it can’t be checked.\(saved) Only fill it in if you’re sure you’re in the right place."
  }
  static let fillAnyway = "Fill anyway"

  static let loginTitle = "Save to Vossken?"
  static func loginText(_ website: String) -> String { "\(website) · new login" }
  static let name = "Name"
  static let nameMissing = "Enter a name"
  static let username = "Username"
  static let websiteLabel = "Website"
  static let passwordLabel = "Password"
  static let hidden = "Hidden"
  static let loginNote =
    "Saved encrypted at the top level of your vault. You can rename or move it later in Vossken."

  static func updateTitle(_ items: [VaultItem]) -> String {
    items.count == 1 ? "Update “\(items[0].name)”?" : "Update a login?"
  }
  static func updateText(_ username: String, _ website: String, replaces: Bool) -> String {
    replaces
      ? "You used a different password for \(username) on \(website)."
      : "Your login for \(username) on \(website) has no password yet."
  }
  static func updateNote(replaces: Bool) -> String {
    replaces ? "Only the password changes. Vossken doesn’t keep the old one." : "Only the password is added."
  }
  static let update = "Update"
  static let saveAsNew = "Save as new item"
  static let existsTitle = "Already in your vault"
  static func existsText(_ item: VaultItem) -> String {
    "This login is saved in “\(item.name)”. Nothing needs to change."
  }

  static let cancel = "Cancel"
  static let back = "Back"
  static let close = "Close"
}

/// Why a request can't go on.
struct FailureText: Equatable {
  let title: String
  let text: String

  static func none(_ website: String) -> FailureText {
    FailureText(
      title: "No passkey for \(website)",
      text: "Your vault has no passkey that fits. Choose another way to sign in.")
  }

  static func excluded(_ website: String) -> FailureText {
    FailureText(
      title: "You already have a passkey",
      text: "Your vault already holds a passkey for this account on \(website).")
  }

  static func notSupported(_ website: String) -> FailureText {
    FailureText(
      title: "This passkey can’t be saved",
      text: "\(website) asks for a kind of passkey that Vossken doesn’t support.")
  }

  static let websiteRefused = FailureText(
    title: "This passkey can’t be saved",
    text:
      "Vossken only saves passkeys for websites with a secure connection (https) and a public domain, like github.com. Local addresses and some browser extensions have none.")

  static var noVault: FailureText {
    FailureText(
      title: "Open Vossken first",
      text: "There is no vault on this \(Texts.device) yet. Set it up in Vossken, then try again.")
  }

  static var noSecretKey: FailureText {
    FailureText(
      title: "Open Vossken first",
      text: "This \(Texts.device) can’t read your Secret Key. Unlock your vault in Vossken once, then try again.")
  }

  static let fillRefused = FailureText(
    title: "Vossken can’t fill in here",
    text: "It only fills in on websites with a secure connection (https) and their own domain.")
  static let nothingToFill = FailureText(
    title: "Nothing to fill in", text: "This item has nothing that fits here.")
  static let loginNotSaved = FailureText(
    title: "This login can’t be saved",
    text: "Vossken needs a password and a website with a secure connection (https). You can add the login in Vossken yourself.")

  static let changed = FailureText(
    title: "The item changed", text: "It was changed just now, so nothing was saved. Try again.")
  static let failed = FailureText(
    title: "That didn’t work", text: "Nothing was saved or sent. Try again.")
}

extension String {
  fileprivate var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
