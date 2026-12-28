#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif
import CryptoKit
import Foundation
import LocalAuthentication

/// Biometric unlock on iOS and macOS. Without an App Group in Info.plist
/// (`VosskenAppGroup`) it is unavailable. The prompt's context authorises the
/// Secure Enclave operation, so there is one prompt per call. Errors carry only
/// a code.
public class VosskenBiolockPlugin: NSObject, FlutterPlugin, BiolockHostApi {
  static let appGroupInfoKey = "VosskenAppGroup"

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    BiolockHostApiSetup.setUp(binaryMessenger: messenger, api: VosskenBiolockPlugin())
  }

  private static func group() throws -> String {
    let g = Bundle.main.object(forInfoDictionaryKey: appGroupInfoKey) as? String ?? ""
    guard !g.isEmpty else { throw BioError.unavailable }
    return g
  }

  private static func checkAccount(_ account: String) throws {
    guard BioVault.isValidAccount(account) else { throw BioError.unknown }
  }

  /// Runs [body] off the main thread and maps every failure to a code-only PigeonError.
  private static func run<T>(_ body: @escaping () async throws -> T) async throws -> T {
    do {
      return try await Task.detached(priority: .userInitiated) { try await body() }.value
    } catch let e as BioError {
      throw PigeonError(code: e.code, message: nil, details: nil)
    } catch {
      throw PigeonError(code: BioError.unknown.code, message: nil, details: nil)
    }
  }

  /// Shows the system prompt. [fallback] empty → no fallback button.
  private static func evaluate(_ prompt: PromptMessage) async throws -> LAContext {
    let context = LAContext()
    context.localizedCancelTitle = prompt.cancel
    context.localizedFallbackTitle = prompt.fallback
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
      throw (error as? LAError).map { BioError(la: $0.code) } ?? BioError.unavailable
    }
    do {
      let ok: Bool = try await withCheckedThrowingContinuation { cont in
        context.evaluatePolicy(
          .deviceOwnerAuthenticationWithBiometrics, localizedReason: prompt.reason
        ) { ok, err in
          if let err { cont.resume(throwing: err) } else { cont.resume(returning: ok) }
        }
      }
      guard ok else { throw BioError.cancelled }
    } catch let e as LAError {
      throw BioError(la: e.code)
    }
    return context
  }

  func support() async throws -> SupportMessage {
    let context = LAContext()
    var error: NSError?
    let can = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    let kind: KindMessage =
      switch context.biometryType {
      case .faceID: .faceId
      case .touchID: .touchId
      default: .other
      }
    let hasGroup = (try? Self.group()) != nil
    var availability: AvailabilityMessage = .unavailable
    if hasGroup && SecureEnclave.isAvailable {
      if can {
        availability = .available
      } else if let la = error as? LAError {
        switch la.code {
        case .biometryNotEnrolled: availability = .notEnrolled
        case .biometryLockout: availability = .available  // unlock reports the lockout
        default: availability = .unavailable
        }
      }
    }
    return SupportMessage(availability: availability, kind: kind)
  }

  func isEnabled(account: String) async throws -> Bool {
    try await Self.run {
      try Self.checkAccount(account)
      return try BioVault.hasBlob(account: account, group: Self.group())
    }
  }

  /// KNOWN LIMIT: the secret arrives as a Foundation `Data` made by the platform channel; it
  /// can't be wiped reliably (copy-on-write). It is released when this call returns.
  func enable(
    account: String, secret: FlutterStandardTypedData, binding: String, prompt: PromptMessage
  ) async throws {
    let value = secret.data
    try await Self.run {
      try Self.checkAccount(account)
      let group = try Self.group()
      let context = try await Self.evaluate(prompt)
      do {
        let pub = try BioVault.createKey(account: account, group: group)
        let sealed = try BioVault.encrypt(
          BioVault.plaintext(binding: binding, secret: value), with: pub)
        // Round trip through the Secure Enclave before anything is stored.
        let back = try BioVault.decrypt(sealed, account: account, group: group, context: context)
        guard try BioVault.secret(from: back, binding: binding) == value else {
          throw BioError.unknown
        }
        try BioVault.saveBlob(
          account: account, group: group, sealed: sealed,
          domainState: BioVault.domainState(context))
      } catch {
        try? BioVault.deleteAll(account: account, group: group)
        throw error
      }
    }
  }

  func unlock(account: String, binding: String, prompt: PromptMessage) async throws
    -> FlutterStandardTypedData
  {
    let data = try await Self.run {
      try Self.checkAccount(account)
      let group = try Self.group()
      guard let blob = try BioVault.readBlob(account: account, group: group) else {
        throw BioError.notEnabled
      }
      let context = try await Self.evaluate(prompt)
      do {
        // Biometrics changed since enable → the key is unusable (`.biometryCurrentSet`).
        if let was = blob.domainState, let now = BioVault.domainState(context), was != now {
          throw BioError.invalidated
        }
        let plain = try BioVault.decrypt(
          blob.sealed, account: account, group: group, context: context)
        return try BioVault.secret(from: plain, binding: binding)
      } catch let e as BioError where e == .invalidated || e == .tampered {
        try? BioVault.deleteAll(account: account, group: group)
        throw e
      }
    }
    return FlutterStandardTypedData(bytes: data)
  }

  func disable(account: String) async throws {
    try await Self.run {
      try Self.checkAccount(account)
      try BioVault.deleteAll(account: account, group: Self.group())
    }
  }

  func bootTimeMillis() throws -> Int64 {
    do {
      return try BioVault.bootTimeMillis()
    } catch {
      throw PigeonError(code: BioError.unknown.code, message: nil, details: nil)
    }
  }
}
