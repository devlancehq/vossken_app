import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_device.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/sync/view_models/devices_viewmodel.dart';
import 'package:vossken_app/ui/sync/widgets/devices_text.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  const error = VosskenException(VosskenError.network, 'Test');

  setUp(() {
    fakes = AppFakes()..unlock();
    fakes.sync.show(SyncPhase.idle);
  });

  Future<DevicesViewModel> open() async {
    final viewModel = DevicesViewModel(syncRepository: fakes.sync);
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  test('knows the devices once they are shown', () async {
    fakes.sync.failNext['devices'] = error;
    final viewModel = await open();
    expect(viewModel.problem, error);
    expect(viewModel.devices, isNull);
    expect(fakes.log, isNot(contains('acknowledgeDevices')));

    await viewModel.load.execute();
    expect(viewModel.problem, isNull);
    expect(viewModel.devices, hasLength(2));
    expect(fakes.log, contains('acknowledgeDevices'));
  });

  test('signs a device out', () async {
    final viewModel = await open();
    fakes.sync.failNext['revokeDevice'] = error;
    await viewModel.signOut.execute('two');
    expect(viewModel.signOut.result, isA<Error<void>>());
    expect(viewModel.activeCount, 2);
    expect(viewModel.signingOutId, isNull);

    await viewModel.signOut.execute('two');
    expect(fakes.sync.revoked, 'two');
    expect(viewModel.activeCount, 1);
    expect(viewModel.devices!.last.revoked, isTrue);
  });

  test('removes a signed-out device', () async {
    final viewModel = await open();
    await viewModel.signOut.execute('two');
    fakes.sync.failNext['removeDevice'] = error;
    await viewModel.remove.execute('two');
    expect(viewModel.devices, hasLength(2));

    await viewModel.remove.execute('two');
    expect(viewModel.devices!.single.thisDevice, isTrue);
  });

  test('drops a device that is gone already', () async {
    final viewModel = await open();
    fakes.sync.failNext['revokeDevice'] = const VosskenException(
      VosskenError.notFound,
      'Test',
    );
    await viewModel.signOut.execute('two');
    expect(viewModel.signOut.result, isA<Ok<void>>());
    expect(viewModel.devices, hasLength(1));
  });

  test('renames this device only', () async {
    final viewModel = await open();
    await viewModel.rename.execute('New name');
    expect(fakes.sync.deviceName, 'New name');
    expect(viewModel.thisDevice!.name, 'New name');
    expect(viewModel.devices!.last.name, 'Old laptop');
  });

  test('describes devices in days', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final now = DateTime.utc(2026, 5, 20, 23, 59);
    String details({
      required DateTime seen,
      DateTime? created,
      bool isThis = false,
      bool revoked = false,
    }) => SyncDevice(
      deviceId: 'id',
      createdDay: created ?? DateTime.utc(2026),
      lastSeenDay: seen,
      thisDevice: isThis,
      revoked: revoked,
    ).details(l10n, now: now);
    final today = DateTime.utc(2026, 5, 20);
    expect(details(seen: today), 'Synced today');
    expect(details(seen: DateTime.utc(2026, 5, 21)), 'Synced today');
    expect(details(seen: DateTime.utc(2026, 5, 19)), 'Synced yesterday');
    expect(details(seen: DateTime.utc(2026, 5, 10)), 'Synced 10 days ago');
    expect(details(seen: today, created: today), 'Joined today');
    expect(
      details(seen: today, created: today, isThis: true),
      'Synced today',
    );
    expect(details(seen: today, revoked: true), 'Signed out');
  });
}
