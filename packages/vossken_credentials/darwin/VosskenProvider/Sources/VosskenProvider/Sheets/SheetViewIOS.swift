#if os(iOS)
  import SwiftUI

  struct SheetView: View {
    @ObservedObject var model: ProviderModel

    var body: some View {
      NavigationStack {
        content
          .navigationBarTitleDisplayMode(.inline)
          .toolbar {
            ToolbarItem(placement: .cancellationAction) { leading }
            if model.step == .save || model.step == .saveLogin {
              ToolbarItem(placement: .confirmationAction) {
                Button(Texts.save) {
                  Task { if model.step == .save { await model.save() } else { await model.saveLogin() } }
                }
              }
            }
          }
      }
      .tint(SheetColors.primary)
    }

    @ViewBuilder private var leading: some View {
      switch model.step {
      case .failed: Button(Texts.close) { Task { await model.closeFailure() } }
      case .replace: Button(Texts.back) { Task { await model.find() } }
      case .confirmFill: Button(Texts.back) { model.backToFill() }
      case .fill where model.isSearching && !model.website.isEmpty:
        Button(Texts.back) { model.stopSearching() }
      case .loginExists: Button(Texts.close) { Task { await model.closeExisting() } }
      default: Button(Texts.cancel) { Task { await model.cancel() } }
      }
    }

    @ViewBuilder private var content: some View {
      switch model.step {
      case .working:
        ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
          .background(Color(.systemGroupedBackground))
      case .unlock: UnlockView(model: model)
      case .save: SaveView(model: model)
      case .choose(let passkeys): ChooseView(model: model, passkeys: passkeys)
      case .replace(_, let losesData):
        MessageView(title: Texts.replaceTitle, text: Texts.replaceText(model.website, losesData: losesData)) {
          FilledButton(title: Texts.replace, isDestructive: true) { Task { await model.save(replacing: true) } }
        }
      case .fill: FillView(model: model)
      case .confirmFill(let item):
        MessageView(title: Texts.confirmTitle(item), text: Texts.confirmText(item)) {
          VStack(spacing: 8) {
            FilledButton(title: Texts.fillAnyway, isDestructive: true) {
              Task { await model.fill(item, anyway: true) }
            }
            Button {
              Task { await model.cancel() }
            } label: {
              Text(Texts.cancel).frame(maxWidth: .infinity, minHeight: 44)
            }
          }
        }
      case .saveLogin: SaveLoginView(model: model)
      case .updateLogin: UpdateLoginView(model: model)
      case .loginExists(let item):
        MessageView(title: Texts.existsTitle, text: Texts.existsText(item)) { EmptyView() }
      case .failed(let failure): MessageView(title: failure.title, text: failure.text) { EmptyView() }
      }
    }
  }

  /// The fox, then what the sheet is about.
  private struct Header: View {
    let title: String
    let text: String

    var body: some View {
      VStack(spacing: 0) {
        Logo(height: 48)
        Text(title).font(.title2.bold()).padding(.top, 16).accessibilityAddTraits(.isHeader)
        Text(text).font(.subheadline).foregroundStyle(.secondary).padding(.top, 6)
      }
      .multilineTextAlignment(.center)
      .foregroundStyle(Color(.label))
      .frame(maxWidth: .infinity)
      .textCase(nil)
      .padding(.horizontal, 8)
      .padding(.vertical, 12)
    }
  }

  /// The title in the bar, where the content needs the room.
  private struct TitleItem: ToolbarContent {
    let title: String
    let text: String

    var body: some ToolbarContent {
      ToolbarItem(placement: .principal) {
        VStack(spacing: 0) {
          Text(title).font(.headline)
          if !text.isEmpty {
            Text(text).font(.caption).foregroundStyle(.secondary).lineLimit(1)
          }
        }
        .accessibilityElement(children: .combine)
      }
    }
  }

  private struct FilledButton: View {
    let title: String
    var isDestructive = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
      Button(action: action) {
        Text(title).font(.headline).frame(maxWidth: .infinity, minHeight: 34)
      }
      .buttonStyle(.borderedProminent)
      .buttonBorderShape(.sheetButton)
      .foregroundStyle(
        isEnabled ? (isDestructive ? SheetColors.onError : SheetColors.onPrimary) : Color(.secondaryLabel))
      .tint(isDestructive ? SheetColors.error : SheetColors.primary)
    }
  }

  /// Lists put a wide gap between a label's icon and its title.
  private struct ButtonLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
      HStack(spacing: 8) {
        configuration.icon
        configuration.title
      }
    }
  }

  extension ButtonBorderShape {
    /// Follows the corners of the system's list rows.
    fileprivate static var sheetButton: ButtonBorderShape {
      if #available(iOS 26.0, *) { .capsule } else { .roundedRectangle(radius: 12) }
    }
  }

  private struct UnlockView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isFocused: Bool

    var body: some View {
      List {
        Section {
          SecureField(Texts.password, text: $model.password)
            .textContentType(.none)
            .submitLabel(.go)
            .focused($isFocused)
            .onSubmit(unlock)
        } header: {
          VStack(spacing: 12) {
            Header(title: Texts.unlockTitle, text: Texts.unlockReason(model.request))
            if let notice = model.notice {
              Label(notice, systemImage: "info.circle")
                .font(.footnote)
                .foregroundStyle(SheetColors.onWarning)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(SheetColors.warning, in: .rect(cornerRadius: 12))
                .textCase(nil)
            }
          }
          .padding(.bottom, 12)
          .listRowInsets(EdgeInsets())
        } footer: {
          if let error = model.error {
            Label(error, systemImage: "exclamationmark.circle.fill").foregroundStyle(SheetColors.error)
          }
        }
        Section {
          VStack(spacing: 12) {
            FilledButton(title: model.isUnlocking ? Texts.unlocking : Texts.unlock, action: unlock)
              .disabled(model.isUnlocking || model.password.isEmpty)
            if model.offersBiometrics {
              Button {
                Task { await model.unlockWithBiometrics() }
              } label: {
                Label(Texts.unlockWith(model.biometricKind), systemImage: model.biometricKind.symbol)
                  .labelStyle(ButtonLabelStyle())
                  .font(.headline)
                  .frame(maxWidth: .infinity, minHeight: 34)
              }
              .buttonStyle(.bordered)
              .buttonBorderShape(.sheetButton)
              .tint(SheetColors.primary)
              .disabled(model.isUnlocking)
            }
          }
          .listRowInsets(EdgeInsets())
          .listRowBackground(Color.clear)
        }
      }
      .scrollDismissesKeyboard(.interactively)
      // With biometrics the keyboard would only be in the way.
      .onAppear { if !model.offersBiometrics { focus() } }
      .onChange(of: model.error) { _, error in if error != nil { focus() } }
      .onChange(of: model.offersBiometrics) { _, offers in if !offers { focus() } }
    }

    private func focus() {
      if model.focusesFields { isFocused = true }
    }

    private func unlock() { Task { await model.unlockWithPassword() } }
  }

  private struct Row: View {
    let circle: ItemCircle.Content
    let text: RowText
    var isSelected: Bool?
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
      Button(action: action) {
        HStack(spacing: 12) {
          ItemCircle(content: circle, size: 36).opacity(isEnabled ? 1 : 0.5)
          VStack(alignment: .leading, spacing: 2) {
            Text(text.title).foregroundStyle(Color(isEnabled ? .label : .secondaryLabel))
            if !text.line.isEmpty { Text(text.line).font(.footnote).foregroundStyle(Color(.secondaryLabel)) }
          }
          Spacer(minLength: 0)
          if isSelected == true {
            Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(SheetColors.primary)
              .accessibilityHidden(true)
          }
        }
        .padding(.vertical, 4)
        .contentShape(.rect)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 48 }
      }
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(isSelected == true ? .isSelected : [])
    }
  }

  private struct SaveView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
      List {
        Section {
          ForEach(model.suggested) { row($0, suggested: true) }
          Row(
            circle: .icon("plus"), text: RowText(title: Texts.newItem, line: Texts.newItemText(model.website)),
            isSelected: model.target == .newItem
          ) { model.target = .newItem }
          if !model.isSearching && !model.others.isEmpty {
            Row(circle: .icon("magnifyingglass"), text: RowText(title: Texts.otherItem, line: "")) {
              model.isSearching = true
              isSearchFocused = true
            }
          }
        } header: {
          Text(Texts.saveTo)
        } footer: {
          if !model.isSearching { Text(Texts.saveNote) }
        }
        if model.isSearching {
          Section {
            SearchField(query: $model.query).focused($isSearchFocused)
            ForEach(model.found.items) { row($0) }
          } footer: {
            VStack(alignment: .leading, spacing: 8) {
              if model.found.items.isEmpty { Text(Texts.searchNone) }
              if model.found.more { Text(Texts.searchMore) }
              Text(Texts.saveNote)
            }
          }
        }
      }
      .scrollDismissesKeyboard(.immediately)
      .toolbar { TitleItem(title: Texts.saveTitle, text: model.saveLine) }
    }

    private func row(_ item: VaultItem, suggested: Bool = false) -> some View {
      Row(
        circle: .item(item.name), text: RowText(item, suggested: suggested),
        isSelected: model.target == item.target
      ) { model.target = item.target }
    }
  }

  private struct SearchField: View {
    @Binding var query: String

    var body: some View {
      HStack {
        Image(systemName: "magnifyingglass").foregroundStyle(.secondary).accessibilityHidden(true)
        TextField(Texts.search, text: $query)
          .autocorrectionDisabled().textInputAutocapitalization(.never)
      }
    }
  }

  private struct FillView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
      List {
        if isSearching { search } else { choices }
      }
      .toolbar {
        if isSearching {
          TitleItem(
            title: model.website.isEmpty ? model.fillTitle : Texts.searchAll, text: model.website)
        }
      }
      .scrollDismissesKeyboard(.immediately)
    }

    private var isSearching: Bool { model.isSearching && model.hasItemsToFill }

    @ViewBuilder private var choices: some View {
      if !model.passkeys.isEmpty {
        Section {
          ForEach(model.passkeys) { passkey in
            Row(circle: .icon("person.badge.key"), text: RowText(passkey)) {
              Task { await model.sign(with: passkey) }
            }
          }
        } header: {
          VStack(alignment: .leading, spacing: 0) {
            header
            Text(Texts.passkeys)
          }
          .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
        }
      }
      Section {
        ForEach(model.suggested) { row($0) }
        if model.hasItemsToFill {
          Row(circle: .icon("magnifyingglass"), text: RowText(title: Texts.searchAll, line: "")) {
            model.isSearching = true
            isSearchFocused = true
          }
        }
      } header: {
        if model.passkeys.isEmpty {
          header.padding(.bottom, 12).listRowInsets(EdgeInsets())
        } else {
          Text(Texts.logins)
        }
      } footer: {
        Text(Texts.fillNote)
      }
    }

    @ViewBuilder private var header: some View {
      if let empty = model.emptyFill {
        Header(title: empty.title, text: empty.text)
      } else {
        Header(title: model.fillTitle, text: Texts.fillText(model.website))
      }
    }

    @ViewBuilder private var search: some View {
      let found = model.foundToFill
      Section {
        SearchField(query: $model.query).focused($isSearchFocused)
        ForEach(found.items) { row($0) }
      } header: {
        if model.website.isEmpty { Text(Texts.fillText(model.website)).textCase(nil) }
      } footer: {
        VStack(alignment: .leading, spacing: 8) {
          if found.items.isEmpty { Text(Texts.searchNone) }
          if found.more { Text(Texts.searchMore) }
          Text(Texts.fillNote)
        }
      }
    }

    private func row(_ item: VaultItem) -> some View {
      Row(circle: .item(item.name), text: RowText(toFill: item)) { Task { await model.fill(item) } }
        .disabled(!item.reason.isEmpty)
    }
  }

  private struct SaveLoginView: View {
    @ObservedObject var model: ProviderModel
    @FocusState private var isNameFocused: Bool

    var body: some View {
      List {
        Section {
          LabeledContent(Texts.name) {
            TextField(Texts.name, text: $model.loginName).focused($isNameFocused)
          }
        } footer: {
          if model.isNameMissing {
            Label(Texts.nameMissing, systemImage: "exclamationmark.circle.fill")
              .foregroundStyle(SheetColors.error)
              .multilineTextAlignment(.leading)
          }
        }
        Section {
          LabeledContent(Texts.username) {
            TextField(Texts.username, text: $model.loginUsername)
              .textContentType(.none).autocorrectionDisabled().textInputAutocapitalization(.never)
          }
          LabeledContent(Texts.websiteLabel, value: model.website)
          LabeledContent(Texts.passwordLabel) {
            Text("••••••••••••").accessibilityLabel(Texts.hidden)
          }
        } footer: {
          Text(Texts.loginNote).multilineTextAlignment(.leading)
        }
      }
      .multilineTextAlignment(.trailing)
      .scrollDismissesKeyboard(.interactively)
      .onChange(of: model.isNameMissing) { _, missing in if missing { isNameFocused = true } }
      .toolbar { TitleItem(title: Texts.loginTitle, text: Texts.loginText(model.website)) }
    }
  }

  private struct UpdateLoginView: View {
    @ObservedObject var model: ProviderModel

    var body: some View {
      List {
        Section {
          ForEach(model.updates) { item in
            Row(
              circle: .item(item.name), text: RowText(item),
              isSelected: model.updates.count > 1 ? model.updated == item : nil
            ) { model.updated = item }
            .allowsHitTesting(model.updates.count > 1)
          }
        } header: {
          Header(
            title: Texts.updateTitle(model.updates),
            text: Texts.updateText(
              model.updates.first?.username ?? "", model.website, replaces: model.updateReplaces)
          )
          .padding(.bottom, 12).listRowInsets(EdgeInsets())
        } footer: {
          Text(Texts.updateNote(replaces: model.updateReplaces))
        }
        Section {
          VStack(spacing: 8) {
            FilledButton(title: Texts.update) { Task { await model.updateLogin() } }
              .disabled(model.updated == nil)
            Button {
              model.saveNewInstead()
            } label: {
              Text(Texts.saveAsNew).frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderless)
          }
          .listRowInsets(EdgeInsets())
          .listRowBackground(Color.clear)
        }
      }
    }
  }

  private struct ChooseView: View {
    let model: ProviderModel
    let passkeys: [VaultPasskey]

    var body: some View {
      List {
        Section {
          ForEach(passkeys) { passkey in
            Row(circle: .item(passkey.itemName), text: RowText(passkey)) {
              Task { await model.sign(with: passkey) }
            }
          }
        } header: {
          Header(title: Texts.chooseTitle, text: Texts.chooseText(model.website))
            .padding(.bottom, 12).listRowInsets(EdgeInsets())
        }
      }
    }
  }

  private struct MessageView<Action: View>: View {
    let title: String
    let text: String
    @ViewBuilder let action: Action

    var body: some View {
      ScrollView {
        VStack(spacing: 24) {
          Header(title: title, text: text)
          action
        }
        .padding([.horizontal, .bottom], 20)
      }
      .background(Color(.systemGroupedBackground))
    }
  }
#endif
