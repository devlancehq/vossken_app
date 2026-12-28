import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/sync/server_link.dart';
import 'package:vossken_app/domain/models/sync/sync_server.dart';

void main() {
  test('toString shows no values', () {
    const link = ServerLink(url: 'address', pin: 'pin', invite: 'invite');
    expect('$link', 'ServerLink');
  });

  test('the host leaves out the usual port only', () {
    expect(SyncServer.hostOf('https://example.com'), 'example.com');
    expect(SyncServer.hostOf('https://example.com:8443'), 'example.com:8443');
  });
}
