import '../../../domain/models/generator/password_options.dart';
import '../../../l10n/l10n.dart';
import '../view_models/generator_viewmodel.dart';

extension GeneratorModeText on GeneratorMode {
  String title(AppLocalizations l10n) => switch (this) {
    GeneratorMode.random => l10n.generatorRandom,
    GeneratorMode.passphrase => l10n.generatorPassphrase,
  };

  /// Names what is made.
  String resultName(AppLocalizations l10n) => switch (this) {
    GeneratorMode.random => l10n.fieldPassword,
    GeneratorMode.passphrase => l10n.generatorPassphrase,
  };

  /// Names what the slider changes.
  String sizeTitle(AppLocalizations l10n) => switch (this) {
    GeneratorMode.random => l10n.generatorLength,
    GeneratorMode.passphrase => l10n.generatorWords,
  };

  String sizeText(AppLocalizations l10n, int size) => switch (this) {
    GeneratorMode.random => l10n.generatorCharacters(size),
    GeneratorMode.passphrase => l10n.generatorWordCount(size),
  };

  String useAction(AppLocalizations l10n) => switch (this) {
    GeneratorMode.random => l10n.generatorUsePassword,
    GeneratorMode.passphrase => l10n.generatorUsePassphrase,
  };
}

extension GeneratorOptionText on GeneratorOption {
  String title(AppLocalizations l10n) => switch (this) {
    GeneratorOption.lower => l10n.generatorLower,
    GeneratorOption.upper => l10n.generatorUpper,
    GeneratorOption.digits => l10n.generatorDigits,
    GeneratorOption.symbols => l10n.generatorSymbols,
    GeneratorOption.noLookAlikes => l10n.generatorNoLookAlikes,
    GeneratorOption.capitalize => l10n.generatorCapitalize,
    GeneratorOption.addNumber => l10n.generatorAddNumber,
    GeneratorOption.hyphens => l10n.generatorHyphens,
  };

  /// What the option does, mostly as an example. The passwords are English in
  /// every language.
  String details(AppLocalizations l10n) => switch (this) {
    GeneratorOption.lower => 'a–z',
    GeneratorOption.upper => 'A–Z',
    GeneratorOption.digits => '0–9',
    GeneratorOption.symbols => r'! # $ & * @',
    GeneratorOption.noLookAlikes => l10n.generatorNoLookAlikesText,
    GeneratorOption.capitalize => 'Harbor',
    GeneratorOption.addNumber => 'lantern7',
    GeneratorOption.hyphens => 'harbor-velvet',
  };
}
