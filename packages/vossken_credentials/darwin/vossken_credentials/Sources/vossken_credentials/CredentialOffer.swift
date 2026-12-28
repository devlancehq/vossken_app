import AuthenticationServices
import Foundation

/// Another app offers its passwords and passkeys. The system opens this app
/// with a token, and the data only comes when it is asked for.
public final class CredentialOffer {
  public static let shared = CredentialOffer()

  private var token: UUID?
  var onOffer: (() -> Void)?

  var isWaiting: Bool { token != nil }

  /// Returns false if the activity is something else.
  @discardableResult
  public func accept(_ activity: NSUserActivity) -> Bool {
    guard #available(iOS 26.0, macOS 26.0, *),
      activity.activityType == ASCredentialExchangeActivity,
      let token = activity.userInfo?[ASCredentialImportToken] as? UUID
    else { return false }
    self.token = token
    onOffer?()
    return true
  }

  /// A token works once.
  @available(iOS 26.0, macOS 26.0, *)
  @MainActor
  func receive() async throws -> (json: Data, sender: String)? {
    guard let token else { return nil }
    self.token = nil
    let data = try await ASCredentialImportManager().importCredentials(token: token)
    return (try Self.encode(data), data.exporterDisplayName)
  }

  @available(iOS 26.0, macOS 26.0, *)
  static func encode(_ data: ASExportedCredentialData) throws -> Data {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    return try encoder.encode(data)
  }
}
