import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/generator/password_options.dart';
import '../../services/core_json.dart';

Json passwordOptionsToJson(PasswordOptions options) => {
  'mode': options.mode.name,
  'length': options.length,
  'lower': options.lower,
  'upper': options.upper,
  'digits': options.digits,
  'symbols': options.symbols,
  'noLookAlikes': options.noLookAlikes,
  'words': options.words,
  'capitalize': options.capitalize,
  'addNumber': options.addNumber,
  'hyphens': options.hyphens,
};

String passwordFromJson(Json json) => str(json, 'password');
