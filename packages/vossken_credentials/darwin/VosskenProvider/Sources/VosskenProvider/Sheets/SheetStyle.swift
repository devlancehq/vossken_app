import SwiftUI

/// The app's own colours.
enum SheetColors {
  static let primary = dynamic(0xC2410C, 0xFF7A2E)
  static let onPrimary = dynamic(0xFFFFFF, 0x2A0F00)
  static let error = dynamic(0xD42A37, 0xFF6369)
  static let onError = dynamic(0xFFFFFF, 0x2A0508)
  static let circle = dynamic(0xFFDBC8, 0x5A2B12)
  static let onCircle = dynamic(0x7A2E04, 0xFFB68F)
  static let warning = dynamic(0xFEF4E2, 0x2A1E08)
  static let onWarning = dynamic(0x8A4B00, 0xFFD68A)

  #if os(macOS)
    static let background = dynamic(0xFFFFFF, 0x191A1D)
    static let footer = dynamic(0xF7F8F9, 0x111214)
    static let text = dynamic(0x16171A, 0xEDEEF0)
    static let mutedText = dynamic(0x5F636B, 0xA0A4AB)
    static let accent = dynamic(0xEFF0F2, 0x222428)
    static let border = dynamic(0xD7D9DD, 0x2E3136)
  #endif

  private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
    #if os(iOS)
      return Color(uiColor: UIColor { UIColor(Color(hex: $0.userInterfaceStyle == .dark ? dark : light)) })
    #else
      return Color(
        nsColor: NSColor(name: nil) {
          NSColor(Color(hex: $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light))
        })
    #endif
  }
}

extension Color {
  fileprivate init(hex: UInt32) {
    self.init(
      .sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255)
  }
}

struct Logo: View {
  let height: CGFloat

  var body: some View {
    Image("Logo", bundle: .module).resizable().scaledToFit().frame(height: height)
      .accessibilityHidden(true)
  }
}

/// An item's letters, or an icon.
struct ItemCircle: View {
  enum Content {
    case item(String)
    case icon(String)
  }

  let content: Content
  let size: CGFloat

  var body: some View {
    ZStack {
      Circle().fill(SheetColors.circle)
      switch content {
      case .item(let name):
        if let letters = ItemTexts.letters(name) {
          Text(letters).font(.system(size: size * 0.38, weight: .semibold))
        } else {
          Image(systemName: "tag").font(.system(size: size * 0.42))
        }
      case .icon(let symbol): Image(systemName: symbol).font(.system(size: size * 0.42, weight: .medium))
      }
    }
    .foregroundStyle(SheetColors.onCircle)
    .frame(width: size, height: size)
    .accessibilityHidden(true)
  }
}

/// What a row says about an item or passkey.
struct RowText {
  let title: String
  let line: String

  init(_ item: VaultItem, suggested: Bool = false) {
    title = item.name
    line = ItemTexts.line(suggested ? Texts.suggested : "", item.username, ItemTexts.path(item.location))
  }

  /// An item to fill in. Says why if it can't be used.
  init(toFill item: VaultItem) {
    title = item.name
    line =
      item.reason.isEmpty
      ? ItemTexts.line(item.username, ItemTexts.path(item.location)) : Texts.reason(item)
  }

  init(_ passkey: VaultPasskey) {
    let account = passkey.userName.isEmpty ? passkey.userDisplayName : passkey.userName
    title = account.isEmpty ? passkey.itemName : account
    line = ItemTexts.line(account.isEmpty ? "" : passkey.itemName, ItemTexts.path(passkey.location))
  }

  init(title: String, line: String) {
    self.title = title
    self.line = line
  }
}

extension VaultItem {
  var target: SaveTarget { .item(id: id, rev: rev) }
}

extension BiometricKind {
  var symbol: String {
    switch self {
    case .faceID: return "faceid"
    case .opticID: return "opticid"
    case .touchID, .none: return "touchid"
    }
  }
}

extension ProviderModel {
  var fillTitle: String { wantsCode ? Texts.codeTitle : Texts.fillTitle }

  /// Said instead of the list if there is nothing for this website.
  var emptyFill: (title: String, text: String)? {
    guard hasItemsToFill || !passkeys.isEmpty else {
      return (Texts.emptyTitle(code: wantsCode), Texts.emptyText(code: wantsCode))
    }
    guard suggested.isEmpty, passkeys.isEmpty, !website.isEmpty else { return nil }
    return (Texts.noneTitle(website, code: wantsCode), Texts.noneText)
  }

  /// "name · website" under the title of the save sheet.
  var saveLine: String {
    guard case .create(let request) = request else { return website }
    return ItemTexts.line(request.userName, website)
  }
}
