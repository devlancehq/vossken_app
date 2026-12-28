import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

abstract final class VosskenFonts {
  static const sans = 'Geist';
  static const mono = 'Geist Mono';

  /// For values in [mono] that must be read character by character. Without
  /// this the font joins some of them, such as two dashes.
  static const separateCharacters = [FontFeature.disable('liga')];

  /// Adds the font licence to the app's licence page.
  static void registerLicense() {
    LicenseRegistry.addLicense(() async* {
      final license = await rootBundle.loadString('assets/fonts/OFL.txt');
      yield LicenseEntryWithLineBreaks(const [sans, mono], license);
    });
  }
}
