import AuthenticationServices

/// Which website the system asks for.
enum ServiceWebsite: Equatable {
  case named(String)
  /// The system doesn't say which website or app asks.
  case unnamed
  /// A page without https.
  case insecure

  /// The system lists the most specific identifier first.
  init(_ identifiers: [ASCredentialServiceIdentifier]) {
    for identifier in identifiers {
      switch identifier.type {
      case .domain:
        self = .named(identifier.identifier.lowercased())
        return
      case .URL:
        guard let url = URLComponents(string: identifier.identifier), url.scheme?.lowercased() == "https",
          let host = url.host, !host.isEmpty
        else {
          self = .insecure
          return
        }
        self = .named(host.lowercased())
        return
      default: continue
      }
    }
    self = .unnamed
  }
}
