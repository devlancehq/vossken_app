#if os(macOS)
  import CoreText
  import SwiftUI

  /// The app's font, from the extension's resources.
  enum SheetFonts {
    private static let registered: Void = {
      for name in ["Geist-Regular", "Geist-Medium", "Geist-SemiBold"] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
      }
    }()

    static func register() { registered }
  }

  extension Font {
    fileprivate static func geist(_ size: CGFloat, _ weight: String = "Regular") -> Font {
      .custom("Geist-\(weight)", size: size)
    }
  }

  struct SheetView: View {
    static let size = CGSize(width: 440, height: 480)

    @ObservedObject var model: ProviderModel

    var body: some View {
      VStack(spacing: 0) {
        HStack(spacing: 8) {
          Logo(height: 20)
          Text(Texts.appName).font(.geist(14, "Medium"))
          Spacer()
          if !model.website.isEmpty {
            Text(model.website).font(.geist(12)).foregroundStyle(SheetColors.mutedText).lineLimit(1)
              .truncationMode(.middle)
              .padding(.horizontal, 10).padding(.vertical, 4)
              .background(SheetColors.accent, in: .capsule)
          }
        }
        .padding(.horizontal, 24).padding(.top, 20)
        content
          .padding(.top, 20)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        Rectangle().fill(SheetColors.border).frame(height: 1)
        HStack(spacing: 8) {
          Spacer()
          buttons
        }
        .padding(.horizontal, 24).padding(.vertical, 14)
        .background(SheetColors.footer)
      }
      .frame(width: Self.size.width, height: Self.size.height)
      .foregroundStyle(SheetColors.text)
      .background(SheetColors.background)
      .tint(SheetColors.primary)
    }

    @ViewBuilder private var content: some View {
      switch model.step {
      case .working: ProgressView().controlSize(.small).frame(maxWidth: .infinity, maxHeight: .infinity)
      case .unlock: Scrolling { UnlockView(model: model) }
      case .save: SaveView(model: model)
      case .choose(let passkeys): ChooseView(model: model, passkeys: passkeys)
      case .replace(_, let losesData):
        Scrolling {
          Header(title: Texts.replaceTitle, text: Texts.replaceText(model.website, losesData: losesData))
        }
      case .fill: FillView(model: model)
      case .confirmFill(let item):
        Scrolling { Header(title: Texts.confirmTitle(item), text: Texts.confirmText(item)) }
      // The system can only save logins on the iPhone.
      case .saveLogin, .updateLogin, .loginExists: EmptyView()
      case .failed(let failure): Scrolling { Header(title: failure.title, text: failure.text) }
      }
    }

    @ViewBuilder private var buttons: some View {
      switch model.step {
      case .failed:
        SheetButton(title: Texts.close, look: .outline) { await model.closeFailure() }
          .keyboardShortcut(.cancelAction)
      case .replace(let target, _):
        SheetButton(title: Texts.back, look: .outline) { await model.find() }
          .keyboardShortcut(.cancelAction)
        SheetButton(title: Texts.replace, look: .destructive) {
          model.target = target
          await model.save(replacing: true)
        }
      case .confirmFill(let item):
        SheetButton(title: Texts.back, look: .outline) { model.backToFill() }
          .keyboardShortcut(.cancelAction)
        SheetButton(title: Texts.fillAnyway, look: .destructive) { await model.fill(item, anyway: true) }
      default:
        SheetButton(title: Texts.cancel, look: .outline) { await model.cancel() }
          .keyboardShortcut(.cancelAction)
        if model.step == .unlock {
          SheetButton(title: model.isUnlocking ? Texts.unlocking : Texts.unlock, look: .primary) {
            await model.unlockWithPassword()
          }
          .keyboardShortcut(.defaultAction)
          .disabled(model.isUnlocking || model.password.isEmpty)
        } else if model.step == .save {
          SheetButton(title: Texts.save, look: .primary) { await model.save() }
            .keyboardShortcut(.defaultAction)
        }
      }
    }
  }

  /// The part of a step that scrolls if it is too long for the sheet.
  private struct Scrolling<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
      ScrollView {
        content
          .padding(.horizontal, 24).padding(.bottom, 24)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .scrollBounceBehavior(.basedOnSize)
    }
  }

  private struct Header: View {
    let title: String
    let text: String

    var body: some View {
      VStack(alignment: .leading, spacing: 6) {
        Text(title).font(.geist(18, "SemiBold")).accessibilityAddTraits(.isHeader)
        Text(text).font(.geist(14)).foregroundStyle(SheetColors.mutedText).lineSpacing(3)
      }
      .fixedSize(horizontal: false, vertical: true)
    }
  }

  private struct SheetButton: View {
    enum Look { case primary, outline, destructive }

    let title: String
    let look: Look
    var symbol: String?
    let action: () async -> Void

    var body: some View {
      Button {
        Task { await action() }
      } label: {
        HStack(spacing: 8) {
          if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
          Text(title)
        }
      }
      .buttonStyle(SheetButtonStyle(look: look))
    }
  }

  private struct SheetButtonStyle: ButtonStyle {
    let look: SheetButton.Look
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
      configuration.label
        .font(.geist(14, "Medium"))
        .foregroundStyle(foreground)
        .padding(.horizontal, 16)
        .frame(height: 36)
        .background(background, in: .rect(cornerRadius: 6))
        .overlay { if look == .outline { RoundedRectangle(cornerRadius: 6).strokeBorder(SheetColors.border) } }
        .opacity(isEnabled ? (configuration.isPressed || isHovered && look != .outline ? 0.88 : 1) : 0.5)
        .contentShape(.rect)
        .onHover { isHovered = $0 }
    }

    private var foreground: Color {
      switch look {
      case .primary: return SheetColors.onPrimary
      case .outline: return SheetColors.text
      case .destructive: return SheetColors.onError
      }
    }

    private var background: Color {
      switch look {
      case .primary: return SheetColors.primary
      case .outline: return isHovered && isEnabled ? SheetColors.accent : SheetColors.background
      case .destructive: return SheetColors.error
      }
    }
  }

  private struct FieldBox: ViewModifier {
    let isFocused: Bool
    var hasError = false

    func body(content: Content) -> some View {
      content
        .textFieldStyle(.plain)
        .font(.geist(14))
        .padding(.horizontal, 12)
        .frame(height: 40)
        .overlay {
          RoundedRectangle(cornerRadius: 6).strokeBorder(
            hasError ? SheetColors.error : isFocused ? SheetColors.primary : SheetColors.border,
            lineWidth: isFocused ? 2 : 1)
        }
    }
  }

  private struct UnlockView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isFocused: Bool

    var body: some View {
      VStack(alignment: .leading, spacing: 16) {
        Header(title: Texts.unlockTitle, text: Texts.unlockReason(model.request))
        if let notice = model.notice {
          HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "info.circle").accessibilityHidden(true)
            Text(notice).fixedSize(horizontal: false, vertical: true)
          }
          .font(.geist(13))
          .foregroundStyle(SheetColors.onWarning)
          .padding(12)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(SheetColors.warning, in: .rect(cornerRadius: 6))
        }
        VStack(alignment: .leading, spacing: 6) {
          Text(Texts.password).font(.geist(14, "Medium")).accessibilityHidden(true)
          SecureField("", text: $model.password)
            .accessibilityLabel(Texts.password)
            .focused($isFocused)
            .modifier(FieldBox(isFocused: isFocused, hasError: model.error != nil))
          if let error = model.error {
            Text(error).font(.geist(13)).foregroundStyle(SheetColors.error)
              .fixedSize(horizontal: false, vertical: true)
          }
        }
        if model.offersBiometrics {
          SheetButton(
            title: Texts.unlockWith(model.biometricKind), look: .outline, symbol: model.biometricKind.symbol
          ) { await model.unlockWithBiometrics() }
          .disabled(model.isUnlocking)
        }
      }
      .onAppear { isFocused = true }
      .onChange(of: model.error) { _, error in if error != nil { isFocused = true } }
    }
  }

  /// The system's plain style would dim the reason why an item doesn't fit.
  private struct RowStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
      configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
  }

  private struct Row: View {
    let circle: ItemCircle.Content
    let text: RowText
    var isSelected: Bool?
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    var body: some View {
      Button(action: action) {
        HStack(spacing: 12) {
          ItemCircle(content: circle, size: 32).opacity(isEnabled ? 1 : 0.5)
          VStack(alignment: .leading, spacing: 2) {
            Text(text.title).font(.geist(14, "Medium")).lineLimit(1)
              .foregroundStyle(isEnabled ? SheetColors.text : SheetColors.mutedText)
            if !text.line.isEmpty {
              Text(text.line).font(.geist(12)).foregroundStyle(SheetColors.mutedText).lineLimit(1)
            }
          }
          Spacer(minLength: 0)
          if isSelected == true {
            Image(systemName: "checkmark").font(.system(size: 13, weight: .semibold))
              .foregroundStyle(SheetColors.primary).accessibilityHidden(true)
          }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 52)
        .background(isEnabled && isHovered || isSelected == true ? SheetColors.accent : .clear)
        .contentShape(.rect)
      }
      .buttonStyle(RowStyle())
      .onHover { isHovered = $0 }
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(isSelected == true ? .isSelected : [])
    }
  }

  /// Rows in one bordered group.
  private struct Rows<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
      VStack(spacing: 0) { content }
        .clipShape(.rect(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(SheetColors.border) }
    }
  }

  private struct SaveView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isSearchFocused: Bool

    private static let search = "search"

    var body: some View {
      let showsOther = !model.isSearching && !model.others.isEmpty
      VStack(alignment: .leading, spacing: 16) {
        Header(title: Texts.saveTitle, text: model.saveLine).padding(.horizontal, 24)
        ScrollViewReader { scroll in
          Scrolling { choices(showsOther: showsOther) }
            // Room for the results below the field.
            .onChange(of: model.isSearching) { _, isSearching in
              if isSearching { scroll.scrollTo(Self.search, anchor: .top) }
            }
        }
      }
    }

    private func choices(showsOther: Bool) -> some View {
      VStack(alignment: .leading, spacing: 16) {
        VStack(alignment: .leading, spacing: 8) {
          Text(Texts.saveTo).font(.geist(14, "Medium"))
          Rows {
            ForEach(model.suggested) { row($0, suggested: true) }
            Row(
              circle: .icon("plus"), text: RowText(title: Texts.newItem, line: Texts.newItemText(model.website)),
              isSelected: model.target == .newItem
            ) { model.target = .newItem }
            if showsOther {
              Row(circle: .icon("magnifyingglass"), text: RowText(title: Texts.otherItem, line: "")) {
                model.isSearching = true
                isSearchFocused = true
              }
            }
          }
        }
        if model.isSearching {
          let found = model.found
          VStack(alignment: .leading, spacing: 8) {
            TextField("", text: $model.query, prompt: Text(Texts.search))
              .accessibilityLabel(Texts.search)
              .focused($isSearchFocused)
              .modifier(FieldBox(isFocused: isSearchFocused))
              .onAppear { isSearchFocused = true }
            if found.items.isEmpty {
              caption(Texts.searchNone)
            } else {
              Rows { ForEach(found.items) { row($0) } }
            }
            if found.more { caption(Texts.searchMore) }
          }
          .id(Self.search)
        }
        caption(Texts.saveNote)
      }
    }

    private func caption(_ text: String) -> some View {
      Text(text).font(.geist(12)).foregroundStyle(SheetColors.mutedText)
    }

    private func row(_ item: VaultItem, suggested: Bool = false) -> some View {
      Row(
        circle: .item(item.name), text: RowText(item, suggested: suggested),
        isSelected: model.target == item.target
      ) { model.target = item.target }
    }
  }

  private struct FillView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isSearchFocused: Bool

    /// Without a website there is nothing to suggest, so all items are shown.
    private var showsAll: Bool { !model.query.isEmpty || model.website.isEmpty }

    var body: some View {
      VStack(alignment: .leading, spacing: 16) {
        Group {
          if let empty = model.emptyFill, !showsAll || !model.hasItemsToFill {
            Header(title: empty.title, text: empty.text)
          } else {
            Header(title: model.fillTitle, text: Texts.fillText(model.website))
          }
        }
        .padding(.horizontal, 24)
        if model.hasItemsToFill {
          TextField("", text: $model.query, prompt: Text(Texts.searchAll))
            .accessibilityLabel(Texts.searchAll)
            .focused($isSearchFocused)
            .modifier(FieldBox(isFocused: isSearchFocused))
            .padding(.horizontal, 24)
        }
        Scrolling { choices }
      }
    }

    private var choices: some View {
      VStack(alignment: .leading, spacing: 16) {
        if showsAll {
          let found = model.foundToFill
          if found.items.isEmpty {
            if model.hasItemsToFill { caption(Texts.searchNone) }
          } else {
            Rows { ForEach(found.items) { row($0) } }
          }
          if found.more { caption(Texts.searchMore) }
        } else {
          if !model.passkeys.isEmpty {
            group(Texts.passkeys) {
              ForEach(model.passkeys) { passkey in
                Row(circle: .icon("person.badge.key"), text: RowText(passkey)) {
                  Task { await model.sign(with: passkey) }
                }
              }
            }
          }
          if !model.suggested.isEmpty {
            group(model.wantsCode ? Texts.codes : Texts.logins) {
              ForEach(model.suggested) { row($0) }
            }
          }
        }
        caption(Texts.fillNote)
      }
    }

    private func group(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
      VStack(alignment: .leading, spacing: 8) {
        Text(title).font(.geist(14, "Medium"))
        Rows(content: rows)
      }
    }

    private func caption(_ text: String) -> some View {
      Text(text).font(.geist(12)).foregroundStyle(SheetColors.mutedText)
    }

    private func row(_ item: VaultItem) -> some View {
      Row(circle: .item(item.name), text: RowText(toFill: item)) { Task { await model.fill(item) } }
        .disabled(!item.reason.isEmpty)
    }
  }

  private struct ChooseView: View {
    let model: ProviderModel
    let passkeys: [VaultPasskey]

    var body: some View {
      VStack(alignment: .leading, spacing: 16) {
        Header(title: Texts.chooseTitle, text: Texts.chooseText(model.website)).padding(.horizontal, 24)
        Scrolling {
          Rows {
            ForEach(passkeys) { passkey in
              Row(circle: .item(passkey.itemName), text: RowText(passkey)) {
                Task { await model.sign(with: passkey) }
              }
            }
          }
        }
      }
    }
  }
#endif
