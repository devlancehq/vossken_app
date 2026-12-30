import AuthenticationServices
import SwiftUI

/// The extension's view controller. The user picks Vossken in the system's sheet,
/// or one of the accounts that the system suggests if they turned that on.
open class ProviderViewController: ASCredentialProviderViewController {
  private var model: ProviderModel?

  open override func prepareCredentialList(
    for serviceIdentifiers: [ASCredentialServiceIdentifier],
    requestParameters: ASPasskeyCredentialRequestParameters
  ) {
    var prf: PRFRequest?
    if #available(iOS 18.0, macOS 15.0, *) {
      prf = requestParameters.extensionInput?.prf.map(PRFRequest.init)
    }
    start(
      .signIn(
        SignInRequest(
          website: requestParameters.relyingPartyIdentifier.lowercased(),
          clientDataHash: requestParameters.clientDataHash,
          allowed: requestParameters.allowedCredentials, acceptsPassword: !serviceIdentifiers.isEmpty,
          prf: prf)))
  }

  open override func prepareCredentialList(for serviceIdentifiers: [ASCredentialServiceIdentifier]) {
    fill(.login, for: serviceIdentifiers)
  }

  @available(iOS 18.0, macOS 15.0, *)
  open override func prepareOneTimeCodeCredentialList(for serviceIdentifiers: [ASCredentialServiceIdentifier]) {
    fill(.code, for: serviceIdentifiers)
  }

  private func fill(
    _ kind: FillRequest.Kind, for serviceIdentifiers: [ASCredentialServiceIdentifier], itemId: String? = nil
  ) {
    switch ServiceWebsite(serviceIdentifiers) {
    case .named(let website): start(.fill(FillRequest(website: website, kind: kind, itemId: itemId)))
    case .unnamed: start(.fill(FillRequest(website: "", kind: kind)))
    case .insecure: start(.fill(FillRequest(website: "", kind: kind)), refusal: .fillRefused)
    }
  }

  #if os(iOS)
    /// From the menu of a text field. The system names no website here. Vossken
    /// offers 2FA codes, as the system has a button for passwords already.
    @available(iOS 18.0, *)
    open override func prepareInterfaceForUserChoosingTextToInsert() {
      start(.fill(FillRequest(website: "", kind: .code, insertsText: true)))
    }

    /// Never saves silently: the vault is locked.
    @available(iOS 26.2, *)
    open override func performWithoutUserInteractionIfPossible(
      savePasswordRequest: ASSavePasswordRequest
    ) {
      // The system asks again when the form with the new password is sent.
      cancel(savePasswordRequest.event == .generatedPasswordFilled ? .failed : .userInteractionRequired)
    }

    @available(iOS 26.2, *)
    open override func prepareInterface(for savePasswordRequest: ASSavePasswordRequest) {
      guard savePasswordRequest.event != .generatedPasswordFilled else { return cancel(.failed) }
      var website = ""
      if case .named(let name) = ServiceWebsite([savePasswordRequest.serviceIdentifier]) { website = name }
      start(
        .saveLogin(
          SaveLoginRequest(
            website: website, title: savePasswordRequest.title ?? "",
            username: savePasswordRequest.credential.user,
            password: savePasswordRequest.credential.password)))
    }
  #endif

  open override func prepareInterface(forPasskeyRegistration registrationRequest: any ASCredentialRequest) {
    guard let request = registrationRequest as? ASPasskeyCredentialRequest,
      let identity = request.credentialIdentity as? ASPasskeyCredentialIdentity
    else { return cancel(.failed) }
    var excluded: [Data] = []
    var prf: PRFRequest?
    if #available(iOS 18.0, macOS 15.0, *) {
      excluded = request.excludedCredentials?.map(\.credentialID) ?? []
      if case .registration(let input) = request.extensionInput { prf = input.prf.map(PRFRequest.init) }
    }
    start(
      .create(
        CreateRequest(
          website: identity.relyingPartyIdentifier.lowercased(), userName: identity.userName,
          userHandle: identity.userHandle, excluded: excluded,
          supported: request.supportedAlgorithms.isEmpty || request.supportedAlgorithms.contains(.ES256),
          prf: prf)),
      clientDataHash: request.clientDataHash)
  }

  // The user picked one of the accounts that the system suggests.

  /// The vault is locked, so the system has to show the sheet.
  open override func provideCredentialWithoutUserInteraction(for credentialRequest: any ASCredentialRequest) {
    cancel(.userInteractionRequired)
  }

  open override func prepareInterfaceToProvideCredential(for credentialRequest: any ASCredentialRequest) {
    let identity = credentialRequest.credentialIdentity
    if let request = credentialRequest as? ASPasskeyCredentialRequest,
      let passkey = identity as? ASPasskeyCredentialIdentity
    {
      var prf: PRFRequest?
      if #available(iOS 18.0, macOS 15.0, *), case .assertion(let input) = request.extensionInput {
        prf = input.prf.map(PRFRequest.init)
      }
      return start(
        .signIn(
          SignInRequest(
            website: passkey.relyingPartyIdentifier.lowercased(), clientDataHash: request.clientDataHash,
            allowed: [passkey.credentialID], prf: prf)))
    }
    var kind = FillRequest.Kind.login
    if #available(iOS 18.0, macOS 15.0, *), credentialRequest.type == .oneTimeCode { kind = .code }
    fill(kind, for: [identity.serviceIdentifier], itemId: identity.recordIdentifier)
  }

  private func start(
    _ request: ProviderRequest, clientDataHash: Data = Data(), refusal: FailureText? = nil
  ) {
    guard model == nil else { return cancel(.failed) }
    let model = ProviderModel(request: request, core: LibVossken.shared, host: AppGroupHost()) {
      [weak self] in self?.answer($0, to: request, clientDataHash)
    }
    self.model = model
    show(SheetView(model: model))
    if let refusal { return model.refuse(refusal) }
    Task { await model.start() }
  }

  private func answer(_ answer: ProviderAnswer, to request: ProviderRequest, _ createHash: Data) {
    switch (answer, request) {
    case (.signedIn(let assertion), .signIn(let request)):
      let credential = ASPasskeyAssertionCredential(
        userHandle: assertion.userHandle, relyingParty: request.website, signature: assertion.signature,
        clientDataHash: request.clientDataHash, authenticatorData: assertion.authenticatorData,
        credentialID: assertion.credentialId)
      if #available(iOS 18.0, macOS 15.0, *) { credential.extensionOutput = assertion.extensionOutput }
      extensionContext.completeAssertionRequest(using: credential)
    case (.created(let registration), .create(let request)):
      let credential = ASPasskeyRegistrationCredential(
        relyingParty: request.website, clientDataHash: createHash, credentialID: registration.credentialId,
        attestationObject: registration.attestationObject)
      if #available(iOS 18.0, macOS 15.0, *) { credential.extensionOutput = registration.extensionOutput }
      extensionContext.completeRegistrationRequest(using: credential)
    case (.login(let login), .fill(let request)) where request.kind == .code:
      complete(code: login.code, asText: request.insertsText)
    case (.login(let login), _):
      extensionContext.completeRequest(
        withSelectedCredential: ASPasswordCredential(user: login.username, password: login.password))
    case (.savedLogin, _): completeSaving()
    case (.cancelled, _): cancel(.userCanceled)
    case (.noPasskey, _): cancel(.credentialIdentityNotFound)
    case (.excluded, _):
      if #available(iOS 18.0, macOS 15.0, *) { cancel(.matchedExcludedCredential) } else { cancel(.failed) }
    default: cancel(.failed)
    }
  }

  private func complete(code: String, asText: Bool) {
    guard #available(iOS 18.0, macOS 15.0, *) else { return cancel(.failed) }
    #if os(iOS)
      if asText { return extensionContext.completeRequest(withTextToInsert: code) }
    #endif
    extensionContext.completeOneTimeCodeRequest(using: ASOneTimeCodeCredential(code: code))
  }

  private func completeSaving() {
    #if os(iOS)
      if #available(iOS 26.2, *) { return extensionContext.completeSavePasswordRequest() }
    #endif
    cancel(.failed)
  }

  private func cancel(_ code: ASExtensionError.Code) {
    extensionContext.cancelRequest(withError: ASExtensionError(code))
  }

  /// The sheet was closed without an answer.
  private func leave() {
    guard let model else { return }
    Task { await model.cancel() }
  }

  #if os(iOS)
    private func show(_ sheet: SheetView) {
      let child = UIHostingController(rootView: sheet)
      addChild(child)
      child.view.frame = view.bounds
      child.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      view.addSubview(child.view)
      child.didMove(toParent: self)
    }

    open override func viewDidDisappear(_ animated: Bool) {
      super.viewDidDisappear(animated)
      leave()
    }
  #else
    open override func loadView() {
      // The sheet keeps this size. The system can lose its content for good when
      // the size changes while it is open.
      view = NSView(frame: NSRect(origin: .zero, size: SheetView.size))
      preferredContentSize = view.frame.size
    }

    func show(_ sheet: SheetView) {
      SheetFonts.register()
      let child = NSHostingController(rootView: sheet)
      child.sizingOptions = []
      addChild(child)
      child.view.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(child.view)
      NSLayoutConstraint.activate([
        child.view.topAnchor.constraint(equalTo: view.topAnchor),
        child.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
        child.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        child.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      ])
    }

    open override func viewDidDisappear() {
      super.viewDidDisappear()
      leave()
    }
  #endif
}
