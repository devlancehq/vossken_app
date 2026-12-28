enum PasswordStrength {
  none,

  /// Shorter than a master password may be.
  tooShort,
  weak,
  fair,
  good,
  strong;

  /// The shortest master password the core accepts, in characters.
  static const minLength = 10;

  /// Whether a new vault may use a password this strong.
  bool get isAcceptable => index >= fair.index;
}
