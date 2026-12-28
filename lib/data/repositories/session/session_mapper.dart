import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/vault/unlock_result.dart';
import '../../services/core_json.dart';

UnlockResult unlockResultFromJson(Json json) =>
    UnlockResult(damagedIds: strings(json['damaged']));

/// Moves when another process wrote to the vault file.
int changeMarkFromStatus(Json json) => integer(json, 'changeMark');

bool lockedFromStatus(Json json) => boolean(json, 'locked');

String vaultIdFromStatus(Json json) => _id(json, 'vaultId');

/// What a biometric key belongs to: this vault on this device. Stored keys
/// are bound to this exact text, so changing it makes them useless.
String biometricBindingFromStatus(Json json) =>
    'vault:${_id(json, 'vaultId')}|bio-unlock|${_id(json, 'deviceId')}|v1';

/// An empty id, or one with a separator, would make a binding ambiguous.
String _id(Json json, String key) {
  final id = str(json, key);
  return id.isEmpty || id.contains('|') ? malformed() : id;
}
