import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/scan/scan_prompt.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/ui/sync/view_models/sync_enable_viewmodel.dart';
import 'package:vossken_app/ui/sync/view_models/sync_setup_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

const _pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
final _invite = 'A' * 43;
final _link =
    'vossken://server?url=https%3A%2F%2Fvault.example.com'
    '&pin=${Uri.encodeQueryComponent(_pin)}&invite=$_invite';
const _prompt = ScanPrompt(
  title: '',
  hint: '',
  details: '',
  close: '',
  instead: '',
  torch: '',
  hidden: '',
);

VosskenException _error(VosskenError error) => VosskenException(error, 'Test');

void main() {
  late AppFakes fakes;

  setUp(() {
    fakes = AppFakes()..unlock();
    fakes.session.password = 'right'.codeUnits;
  });

  SyncEnableViewModel create() {
    final viewModel = SyncEnableViewModel(
      syncRepository: fakes.sync,
      syncEnableUseCase: fakes.syncEnable,
      scanQrUseCase: fakes.scanQr,
      serverLinkRepository: fakes.serverLinks,
      clipboardRepository: fakes.clipboard,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  Future<SyncEnableViewModel> confirming({String? invite}) async {
    final viewModel = create()
      ..setAddress('vault.example.com')
      ..setPin(_pin)
      ..setInvite(invite ?? _invite);
    await viewModel.check.execute();
    viewModel
      ..showConfirm()
      ..setPassword('right');
    return viewModel;
  }

  test('checks the server, then turns sync on', () async {
    final viewModel = create();
    expect(viewModel.canCheck, isFalse);
    viewModel
      ..setAddress(' vault.example.com ')
      ..setPin(' $_pin')
      ..setInvite('$_invite ');
    expect(viewModel.canCheck, isTrue);
    await viewModel.check.execute();
    expect(viewModel.step, SyncSetupStep.checked);
    expect(viewModel.server!.origin, 'https://vault.example.com');
    viewModel.showConfirm();
    expect(viewModel.canFinish, isFalse);
    expect(viewModel.deviceName, 'Test phone');
    viewModel.setPassword('right');
    await viewModel.finish.execute();
    expect((viewModel.finish.result! as Ok<bool>).value, isTrue);
    expect(fakes.sync.invite, _invite);
    expect(fakes.sync.deviceName, 'Test phone');
    expect(fakes.sync.phase, SyncPhase.syncing);
  });

  for (final (address, pin, invite, problem) in [
    ('http://a.example', _pin, '', SyncSetupProblem.invalidAddress),
    ('https://a.example/path', _pin, '', SyncSetupProblem.invalidAddress),
    ('a b', _pin, '', SyncSetupProblem.invalidAddress),
    ('a.example', 'sha256/short', '', SyncSetupProblem.invalidPin),
    ('a.example', _pin, 'short', SyncSetupProblem.invalidInvite),
  ]) {
    test('asks nothing of "$address" with "$pin" and "$invite"', () async {
      final viewModel = create()
        ..setAddress(address)
        ..setPin(pin)
        ..setInvite(invite);
      await viewModel.check.execute();
      expect(viewModel.problem, problem);
      expect(viewModel.step, SyncSetupStep.server);
      expect(fakes.log, isNot(contains('checkServer')));
      viewModel.setPin(_pin);
      expect(viewModel.problem, isNull);
    });
  }

  for (final (error, problem) in [
    (VosskenError.network, SyncSetupProblem.unreachable),
    (VosskenError.serverIdentityChanged, SyncSetupProblem.wrongPin),
    (VosskenError.invalidArgument, SyncSetupProblem.invalidAddress),
    (VosskenError.serverUnsupported, SyncSetupProblem.unsupportedServer),
    (VosskenError.serverError, SyncSetupProblem.serverFailed),
    (VosskenError.tooManyRequests, SyncSetupProblem.tooManyAttempts),
  ]) {
    test('explains $error', () async {
      fakes.sync.failNext['checkServer'] = _error(error);
      final viewModel = create()
        ..setAddress('a.example')
        ..setPin(_pin);
      await viewModel.check.execute();
      expect(viewModel.problem, problem);
      expect(viewModel.step, SyncSetupStep.server);
    });
  }

  test('reports what has nothing to do with the server', () async {
    fakes.sync.failNext['checkServer'] = _error(VosskenError.locked);
    final viewModel = create()
      ..setAddress('a.example')
      ..setPin(_pin);
    await viewModel.check.execute();
    expect(viewModel.check.result, isA<Error<void>>());
    expect(viewModel.problem, isNull);
  });

  test('a wrong password sends nothing', () async {
    final viewModel = await confirming()
      ..setPassword('wrong');
    fakes.session.failNext['verifyPassword'] = _error(
      VosskenError.wrongPassword,
    );
    await viewModel.finish.execute();
    expect(viewModel.problem, SyncSetupProblem.wrongPassword);
    expect(viewModel.step, SyncSetupStep.confirm);
    expect(fakes.log, isNot(contains('enableSync')));
    viewModel.setPassword('right');
    expect(viewModel.problem, isNull);
  });

  for (final (invite, problem) in [
    (null, SyncSetupProblem.refusedInvite),
    ('', SyncSetupProblem.missingInvite),
  ]) {
    test('goes back to the invite: $problem', () async {
      final viewModel = await confirming(invite: invite);
      fakes.sync.failNext['enableSync'] = _error(
        VosskenError.signUpNotAllowed,
      );
      await viewModel.finish.execute();
      expect((viewModel.finish.result! as Ok<bool>).value, isFalse);
      expect(viewModel.step, SyncSetupStep.server);
      expect(viewModel.problem, problem);
      expect(viewModel.canFinish, isFalse);
    });
  }

  test('stays when the server fails during the upload', () async {
    final viewModel = await confirming();
    for (final (error, problem) in [
      (VosskenError.network, SyncSetupProblem.unreachable),
      (VosskenError.conflict, SyncSetupProblem.vaultTaken),
    ]) {
      fakes.sync.failNext['enableSync'] = _error(error);
      await viewModel.finish.execute();
      expect(viewModel.problem, problem);
      expect(viewModel.step, SyncSetupStep.confirm);
    }
  });

  test('is on even if its login could not be stored', () async {
    final viewModel = await confirming();
    fakes.sync.failNext['enableSync'] = const AppException(
      AppError.syncLoginStoreFailed,
    );
    await viewModel.finish.execute();
    expect((viewModel.finish.result! as Ok<bool>).value, isTrue);
  });

  group('a link', () {
    void expectFilled(SyncEnableViewModel viewModel) {
      expect(viewModel.address, 'https://vault.example.com');
      expect(viewModel.pin, _pin);
      expect(viewModel.invite, _invite);
      expect(viewModel.linkError, isNull);
    }

    test('that was opened fills in everything', () {
      fakes.serverLinks.accept(Uri.parse(_link));
      expectFilled(create());
      expect(fakes.serverLinks.pending, isNull);
    });

    test('that is opened meanwhile starts again', () async {
      final viewModel = await confirming();
      fakes.serverLinks.accept(Uri.parse(_link));
      expectFilled(viewModel);
      expect(viewModel.step, SyncSetupStep.server);
      expect(viewModel.canFinish, isFalse);
    });

    test('can be typed into any field', () {
      expectFilled(create()..setPin(_link));
    });

    test('can be pasted', () async {
      final viewModel = create();
      await viewModel.pasteLink.execute();
      expect(viewModel.linkError, AppError.invalidServerLink);
      fakes.clipboard.text = 'https://vault.example.com';
      await viewModel.pasteLink.execute();
      expect(viewModel.linkError, AppError.invalidServerLink);
      fakes.clipboard.text = '$_link\n';
      await viewModel.pasteLink.execute();
      expectFilled(viewModel);
    });

    test('can be scanned', () async {
      final viewModel = create();
      await viewModel.scan.execute(_prompt);
      expect(viewModel.linkError, isNull);
      fakes.scanner.scanned = const Result.ok('hello');
      await viewModel.scan.execute(_prompt);
      expect(viewModel.linkError, AppError.scanNotServerCode);
      fakes.scanner.scanned = Result.ok(_link);
      await viewModel.scan.execute(_prompt);
      expectFilled(viewModel);
    });
  });

  test('keeps a name that was typed first', () async {
    final viewModel = create()..setDeviceName('Mine');
    await pumpEventQueue();
    expect(viewModel.deviceName, 'Mine');
  });
}
