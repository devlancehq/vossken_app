import Foundation

/// How the sheets name and find items.
enum ItemTexts {
  /// The one or two letters in an item's circle, as in the app. Nil if there are none.
  static func letters(_ name: String) -> String? {
    let words = name.split(whereSeparator: \.isWhitespace)
      .map { $0.filter(isLetterOrDigit) }.filter { !$0.isEmpty }
    guard let first = words.first else { return nil }
    guard words.count > 1 else { return first.prefix(2).uppercased() }
    return (String(first.first!) + String(words[1].first!)).uppercased()
  }

  private static func isLetterOrDigit(_ character: Character) -> Bool {
    switch character.unicodeScalars.first?.properties.generalCategory {
    case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter,
      .decimalNumber, .letterNumber, .otherNumber:
      return true
    default: return false
    }
  }

  static func path(_ location: [String]) -> String { location.joined(separator: " › ") }

  static func line(_ parts: String...) -> String {
    parts.filter { !$0.isEmpty }.joined(separator: " · ")
  }

  /// Items with every word of [query] in their name, username or folders.
  static func search(_ items: [VaultItem], _ query: String) -> [VaultItem] {
    let words = query.lowercased().split(whereSeparator: \.isWhitespace)
    return items.filter { item in
      let text = ([item.name, item.username] + item.location).joined(separator: "\n").lowercased()
      return words.allSatisfy { text.contains($0) }
    }
  }
}
