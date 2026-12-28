import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/import_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/onboarding/view_models/restore_vault_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late RestoreVaultViewModel viewModel;
  var isDisposed = false;

  void dispose() {
    if (!isDisposed) viewModel.dispose();
    isDisposed = true;
  }

  setUp(() {
    fakes = AppFakes();
    viewModel = RestoreVaultViewModel(
      backupRepository: fakes.backups,
      vaultSetupUseCase: fakes.vaultSetup,
      autoLockRepository: fakes.autoLock,
    );
    isDisposed = false;
    addTearDown(dispose);
  });

  Result<Never> core(VosskenError error) =>
      Result.error(VosskenException(error, 'Test'));

  Future<void> pick() => viewModel.pick.execute();

  Future<void> pickAndType() async {
    await pick();
    viewModel
      ..setPassword('right')
      ..setSecretKey(' V1-KEY ');
  }

  Future<Result<ImportResult?>?> restore() async {
    await viewModel.restore.execute();
    return viewModel.restore.result;
  }

  final needsCorrection = isA<Ok<ImportResult?>>().having(
    (r) => r.value,
    'value',
    isNull,
  );
  final failed = isA<Error<ImportResult?>>();

  test('restores with the typed password and Secret Key', () async {
    await pick();
    expect(viewModel.fileName, 'vossken-backup');
    expect(viewModel.canRestore, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canRestore, isFalse);
    viewModel.setSecretKey(' V1-KEY ');
    expect(viewModel.canRestore, isTrue);

    final result = await restore();
    expect((result! as Ok<ImportResult?>).value!.added, 1);
    expect(fakes.session.state, VaultState.unlocked);
    expect(fakes.secretKeys.stored, 'V1-KEY'.codeUnits);
    expect(viewModel.info, isNull);
  });

  test('keeps the file when another pick is cancelled', () async {
    await pickAndType();
    fakes.backups.picked = const Result.ok(null);
    await pick();
    expect(viewModel.canRestore, isTrue);
  });

  test('forgets what was typed when another file is picked', () async {
    await pickAndType();
    await pick();
    expect(viewModel.info, isNotNull);
    expect(viewModel.canRestore, isFalse);
  });

  test('tells when a file is not a backup', () async {
    fakes.backups.infoResult = core(VosskenError.invalidArgument);
    await pick();
    expect(viewModel.problem, RestoreProblem.unusableFile);
    expect(viewModel.info, isNull);

    fakes.backups.picked = const Result.error(
      AppException(AppError.fileTooLarge),
    );
    await pick();
    expect(viewModel.problem, RestoreProblem.unusableFile);
  });

  test('can be corrected', () async {
    await pickAndType();
    fakes.backups.restored = core(VosskenError.wrongPassword);
    expect(await restore(), needsCorrection);
    expect(viewModel.problem, RestoreProblem.wrongKeys);
    viewModel.setPassword('other');
    expect(viewModel.problem, isNull);

    fakes.backups.restored = core(VosskenError.invalidArgument);
    expect(await restore(), needsCorrection);
    expect(viewModel.problem, RestoreProblem.invalidSecretKey);
    expect(viewModel.canRestore, isTrue);
    expect(fakes.session.state, VaultState.none);
    expect(fakes.secretKeys.stored, isNull);
  });

  test('needs a new file after other failures', () async {
    await pickAndType();
    fakes.backups.restored = core(VosskenError.tampered);
    expect(await restore(), needsCorrection);
    expect(viewModel.problem, RestoreProblem.damagedFile);
    expect(viewModel.info, isNull);

    await pickAndType();
    fakes.backups.restored = core(VosskenError.ioError);
    expect(await restore(), failed);
    expect(viewModel.info, isNull);
  });

  test('says that there is already a vault', () async {
    await pickAndType();
    fakes.backups.restored = core(VosskenError.conflict);
    expect(
      ((await restore())! as Error<ImportResult?>).error,
      isA<AppException>().having(
        (e) => e.error,
        'error',
        AppError.vaultExists,
      ),
    );
  });

  test('deletes the copy when the user leaves', () async {
    await pick();
    expect(fakes.log, isNot(contains('discardPicked')));
    dispose();
    expect(fakes.log, contains('discardPicked'));
  });
}
