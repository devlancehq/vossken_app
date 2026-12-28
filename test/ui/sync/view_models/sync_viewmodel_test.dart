import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/sync/view_models/sync_listener_viewmodel.dart';
import 'package:vossken_app/ui/sync/view_models/sync_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  group('the page', () {
    late SyncViewModel viewModel;

    setUp(() {
      fakes.sync.show(SyncPhase.idle);
      viewModel = SyncViewModel(
        syncRepository: fakes.sync,
        sessionRepository: fakes.session,
        clipboardRepository: fakes.clipboard,
        conflictRepository: fakes.conflicts,
      );
    });
    tearDown(() => viewModel.dispose());

    test('copies the vault ID', () async {
      await pumpEventQueue();
      expect(viewModel.vaultId, SessionRepositoryFake.vaultIdValue);
      fakes.clipboard.failCopy = true;
      await viewModel.copyVaultId.execute();
      expect(viewModel.copyVaultId.result, isA<Error<void>>());
      expect(viewModel.copied, isFalse);
      fakes.clipboard.failCopy = false;
      await viewModel.copyVaultId.execute();
      expect(fakes.clipboard.plain, SessionRepositoryFake.vaultIdValue);
      expect(viewModel.copied, isTrue);
    });

    test('syncs only when a run can help', () async {
      for (final phase in SyncPhase.values) {
        fakes.sync.show(phase);
        expect(
          viewModel.canSync,
          phase == SyncPhase.idle || phase == SyncPhase.stopped,
          reason: '$phase',
        );
      }
      await viewModel.syncNow.execute();
      expect(fakes.log, contains('syncNow'));
    });

    test('warns about a server that misbehaved', () {
      expect(viewModel.hasServerMisbehaved, isFalse);
      fakes.sync.show(
        SyncPhase.idle,
        lastResult: const SyncResult(rolledBack: 1),
      );
      expect(viewModel.hasServerMisbehaved, isTrue);
    });

    test('turns sync off', () async {
      fakes.sync.failNext['disableSync'] = const VosskenException(
        VosskenError.network,
        'Test',
      );
      await viewModel.turnOff.execute(true);
      expect(
        ((viewModel.turnOff.result! as Error<void>).error as AppException)
            .error,
        AppError.syncCopyNotDeleted,
      );
      expect(viewModel.isOn, isTrue);
      await viewModel.turnOff.execute(false);
      expect(viewModel.isOn, isFalse);
      expect(fakes.sync.deletedFromServer, isFalse);
    });
  });

  group('an opened link', () {
    final link = Uri.parse(
      'vossken://server?url=https%3A%2F%2Fvault.example.com'
      '&pin=sha256%2FYlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84%3D',
    );
    late SyncListenerViewModel viewModel;

    setUp(
      () => viewModel = SyncListenerViewModel(
        syncRepository: fakes.sync,
        serverLinkRepository: fakes.serverLinks,
        sessionRepository: fakes.session,
      ),
    );
    tearDown(() => viewModel.dispose());

    Matcher error(AppError error) => isA<Error<ServerLinkTarget>>().having(
      (result) => (result.error as AppException).error,
      'error',
      error,
    );

    test('looks for changes from outside when the app is shown', () {
      viewModel.setForeground(false);
      expect(fakes.log, isNot(contains('checkOutsideChanges')));
      viewModel.setForeground(true);
      expect(fakes.log, contains('checkOutsideChanges'));
    });

    test('leads to the setup, which takes it', () async {
      expect(await viewModel.openLink(), isNull);
      fakes.serverLinks.accept(link);
      final target = await viewModel.openLink();
      expect((target! as Ok).value, ServerLinkTarget.setUp);
      expect(fakes.serverLinks.pending, isNotNull);
    });

    test('leads to the sync page when sync is on', () async {
      fakes.sync.show(SyncPhase.idle);
      fakes.serverLinks.accept(link);
      final target = await viewModel.openLink();
      expect((target! as Ok).value, ServerLinkTarget.sync);
      expect(fakes.serverLinks.pending, isNull);
    });

    test('waits while the vault is locked', () async {
      fakes.lockedVault();
      fakes.serverLinks.accept(link);
      expect(await viewModel.openLink(), isNull);
      expect(fakes.serverLinks.pending, isNotNull);
    });

    test('needs a vault', () async {
      fakes.session.state = VaultState.none;
      fakes.serverLinks.accept(link);
      expect(
        await viewModel.openLink(),
        error(AppError.serverLinkWithoutVault),
      );
      expect(fakes.serverLinks.pending, isNull);
    });

    test('is refused if it is wrong', () async {
      fakes.serverLinks.accept(Uri.parse('vossken://server'));
      expect(await viewModel.openLink(), error(AppError.invalidServerLink));
      expect(await viewModel.openLink(), isNull);
    });
  });
}
