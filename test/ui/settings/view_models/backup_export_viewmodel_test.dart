import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/export_outcome.dart';
import 'package:vossken_app/domain/models/backup/export_result.dart';
import 'package:vossken_app/ui/settings/view_models/backup_export_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  const saved = ExportOutcome.saved(ExportResult(records: 3, damagedIds: []));
  late AppFakes fakes;
  late BackupExportViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = BackupExportViewModel(
      backupExportUseCase: fakes.backupExport,
      autoLockRepository: fakes.autoLock,
    );
    addTearDown(viewModel.dispose);
  });

  Future<Result<ExportOutcome?>?> export() async {
    await viewModel.export.execute();
    return viewModel.export.result;
  }

  Matcher ended(ExportOutcome? outcome) => isA<Ok<ExportOutcome?>>().having(
    (result) => result.value,
    'value',
    outcome,
  );

  test('needs a password', () {
    expect(viewModel.canExport, isFalse);
    viewModel.setPassword('right');
    expect(viewModel.canExport, isTrue);
    expect(fakes.autoLock.activities, 1);
  });

  test('shows and hides the password', () {
    expect(viewModel.obscurePassword, isTrue);
    viewModel.toggleObscurePassword();
    expect(viewModel.obscurePassword, isFalse);
  });

  test('forgets the password once a backup is saved', () async {
    fakes.backups.exported = const Result.ok(saved);
    viewModel.setPassword('right');
    expect(await export(), ended(saved));
    expect(viewModel.canExport, isFalse);
    expect(fakes.autoLock.sheets, 1);
    expect(fakes.settings.settings.lastBackup, isNotNull);
  });

  test('keeps the password when saving is cancelled', () async {
    viewModel.setPassword('right');
    expect(await export(), ended(const ExportOutcome.cancelled()));
    expect(viewModel.canExport, isTrue);
    expect(fakes.settings.settings.lastBackup, isNull);
  });

  test('exports nothing with a wrong password', () async {
    fakes.session.failNext['verifyPassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    viewModel.setPassword('wrong');
    expect(await export(), ended(null));
    expect(viewModel.isPasswordWrong, isTrue);
    expect(fakes.log, isNot(contains('export')));

    viewModel.setPassword('right');
    expect(viewModel.isPasswordWrong, isFalse);
  });

  test('passes on other errors', () async {
    fakes.backups.exported = const Result.error(
      AppException(AppError.fileFailed),
    );
    viewModel.setPassword('right');
    expect(await export(), isA<Error<ExportOutcome?>>());
    expect(viewModel.isPasswordWrong, isFalse);
    expect(viewModel.canExport, isTrue);
  });
}
