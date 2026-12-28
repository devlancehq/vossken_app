import 'package:vossken_core/vossken_core.dart' show Json;

import '../../../domain/models/sync/sync_device.dart';
import '../../../domain/models/sync/sync_result.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/models/sync/sync_status.dart';
import '../../services/core_json.dart' as json;

SyncServer syncServerFromCore(Json data) => SyncServer(
  origin: json.str(data, 'origin'),
  pin: json.str(data, 'pin'),
  api: json.integer(data, 'api'),
);

SyncStatus syncStatusFromCore(Json data) => SyncStatus(
  on: json.boolean(data, 'on'),
  origin: json.str(data, 'origin'),
  pin: json.str(data, 'pin'),
  pending: json.integer(data, 'pending'),
  quarantined: json.integer(data, 'quarantined'),
  loginNeeded: json.boolean(data, 'loginNeeded'),
  signedOut: json.boolean(data, 'signedOut'),
  newDevices: json.integer(data, 'newDevices'),
);

SyncResult syncResultFromCore(Json data) => SyncResult(
  added: json.integer(data, 'added'),
  updated: json.integer(data, 'updated'),
  deleted: json.integer(data, 'deleted'),
  conflictCopies: json.integer(data, 'conflictCopies'),
  editBeatDelete: json.integer(data, 'editBeatDelete'),
  repaired: json.integer(data, 'repaired'),
  skipped: json.integer(data, 'skipped'),
  quarantined: json.integer(data, 'quarantined'),
  pushed: json.integer(data, 'pushed'),
  pending: json.integer(data, 'pending'),
  serverReset: json.boolean(data, 'serverReset'),
  withheld: json.integer(data, 'withheld'),
  rolledBack: json.integer(data, 'rolledBack'),
);

List<SyncDevice> syncDevicesFromCore(Json data) => List.unmodifiable([
  for (final device in json.list(data['devices'])) _device(json.map(device)),
]);

SyncDevice _device(Json data) => SyncDevice(
  deviceId: json.str(data, 'deviceId'),
  name: json.optStr(data, 'name'),
  platform: json.optStr(data, 'platform'),
  createdDay: _day(json.str(data, 'createdDay')),
  lastSeenDay: _day(json.str(data, 'lastSeenDay')),
  revoked: json.boolean(data, 'revoked'),
  thisDevice: json.boolean(data, 'thisDevice'),
);

/// `YYYY-MM-DD` in UTC. Comparing with the input rules out other formats and
/// days that don't exist.
DateTime _day(String text) {
  final day = DateTime.tryParse('${text}T00:00:00Z');
  if (day == null || day.toIso8601String().substring(0, 10) != text) {
    json.malformed();
  }
  return day;
}
