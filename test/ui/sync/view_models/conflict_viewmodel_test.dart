import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/conflict/conflict_choice.dart';
import 'package:vossken_app/domain/models/conflict/conflict_comparison.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/ui/sync/view_models/conflict_viewmodel.dart';
import 'package:vossken_app/ui/sync/view_models/conflicts_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/conflict_samples.dart';

void main() {
  late AppFakes fakes;
  const error = VosskenException(VosskenError.ioError, 'Test');

  setUp(() {
    fakes = AppFakes()..unlock();
    final conflict = testConflict('a', 'GitHub');
    fakes.conflicts.seed([conflict]);
    fakes.items.seed([conflict.item, conflict.copy]);
    fakes.items.secrets.addAll({'a-pass': 'new', 'a-pass2': 'old'});
  });

  ConflictViewModel create() => ConflictViewModel(
    copyId: 'a-copy',
    conflictRepository: fakes.conflicts,
    itemRepository: fakes.items,
    folderRepository: fakes.folders,
    screenProtectionRepository: fakes.screen,
    sessionRepository: fakes.session,
  );

  Future<ConflictViewModel> open() async {
    final viewModel = create();
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  FieldComparison field(ConflictViewModel viewModel, FieldKind kind) =>
      viewModel.comparison!.fields.firstWhere((f) => f.field.kind == kind);

  group('the list', () {
    Future<ConflictsViewModel> openList() async {
      final viewModel = ConflictsViewModel(
        conflictRepository: fakes.conflicts,
      );
      addTearDown(viewModel.dispose);
      await pumpEventQueue();
      return viewModel;
    }

    test('loads again after a failure and after changes', () async {
      fakes.conflicts.failNext['listConflicts'] = error;
      final viewModel = await openList();
      expect(viewModel.problem, error);
      expect(viewModel.conflicts, isNull);

      await viewModel.load.execute();
      expect(viewModel.problem, isNull);
      expect(viewModel.conflicts, hasLength(1));

      fakes.conflicts
        ..seed([testConflict('b', 'Bank')])
        ..remove('a-copy');
      await pumpEventQueue();
      expect(viewModel.conflicts!.single.item.name, 'Bank');
    });

    test('remembers what was decided', () async {
      final viewModel = await openList();
      viewModel.addOutcome((name: 'GitHub', choice: ConflictChoice.both));
      expect(viewModel.outcomes.single.name, 'GitHub');
    });
  });

  test('carries out each choice', () async {
    for (final choice in ConflictChoice.values) {
      fakes.conflicts.seed([testConflict('a', 'GitHub')]);
      final viewModel = await open();
      expect(viewModel.choice, ConflictChoice.current);
      viewModel.setChoice(choice);
      await viewModel.keep.execute();
      await pumpEventQueue();
      expect(
        viewModel.keep.result,
        isA<Ok<ConflictChoice>>().having((r) => r.value, 'value', choice),
      );
      expect(fakes.conflicts.choices['a-copy'], choice);
      // Only a conflict that was settled elsewhere is gone.
      expect(viewModel.isGone, isFalse);
    }
  });

  test('shows the new state when a version changed meanwhile', () async {
    final viewModel = await open();
    fakes.conflicts.failNext['resolveConflict'] = const VosskenException(
      VosskenError.conflict,
      'Test',
    );
    final conflict = testConflict('a', 'GitHub');
    await viewModel.keep.execute();
    expect(viewModel.keep.result, isA<Error<ConflictChoice>>());
    fakes.conflicts.seed([
      conflict.copyWith(item: conflict.item.copyWith(rev: '2')),
    ]);
    await pumpEventQueue();
    expect(viewModel.comparison!.item.rev, '2');
    expect(viewModel.isGone, isFalse);

    await viewModel.keep.execute();
    expect(viewModel.keep.result, isA<Ok<ConflictChoice>>());
  });

  test('is gone once it was settled elsewhere', () async {
    final viewModel = await open();
    fakes.conflicts.remove('a-copy');
    await pumpEventQueue();
    expect(viewModel.isGone, isTrue);
  });

  test('loads again after a failure', () async {
    fakes.conflicts.failNext['getConflict'] = error;
    final viewModel = await open();
    expect(viewModel.problem, error);
    await viewModel.load.execute();
    expect(viewModel.problem, isNull);
    expect(viewModel.comparison, isNotNull);
  });

  group('hidden values', () {
    test('are shown side by side and protected', () async {
      final viewModel = await open();
      final password = field(viewModel, FieldKind.password);
      expect(viewModel.canReveal(password), isTrue);
      expect(viewModel.canReveal(field(viewModel, FieldKind.username)), false);
      expect(viewModel.canReveal(field(viewModel, FieldKind.totp)), isFalse);

      await viewModel.toggle.execute(password);
      expect(viewModel.revealed(password), (inItem: 'new', inCopy: 'old'));
      expect(fakes.screen.holders, 1);

      await viewModel.toggle.execute(password);
      expect(viewModel.revealed(password), isNull);
      expect(fakes.screen.holders, 0);
    });

    test('hide when the screen is recorded or the vault locks', () async {
      final viewModel = await open();
      final password = field(viewModel, FieldKind.password);
      await viewModel.toggle.execute(password);
      fakes.screen.isCaptured = true;
      expect(viewModel.revealed(password), isNull);
      await viewModel.toggle.execute(password);
      expect(viewModel.toggle.result, isA<Error<void>>());
      expect(viewModel.revealed(password), isNull);

      fakes.screen.isCaptured = false;
      await viewModel.toggle.execute(password);
      expect(viewModel.revealed(password), isNotNull);
      await fakes.session.lock();
      expect(viewModel.revealed(password), isNull);
      expect(fakes.screen.holders, 0);
    });

    test('hide when a version changed', () async {
      final viewModel = await open();
      final password = field(viewModel, FieldKind.password);
      await viewModel.toggle.execute(password);
      final conflict = testConflict('a', 'GitHub');
      fakes.conflicts.seed([
        conflict.copyWith(copy: conflict.copy.copyWith(rev: '2')),
      ]);
      await pumpEventQueue();
      expect(viewModel.revealed(password), isNull);
    });

    test('stay hidden after a failure', () async {
      final viewModel = await open();
      final password = field(viewModel, FieldKind.password);
      fakes.items.failNext['reveal'] = error;
      await viewModel.toggle.execute(password);
      expect(viewModel.toggle.result, isA<Error<void>>());
      expect(viewModel.revealed(password), isNull);
      expect(fakes.screen.holders, 0);
    });

    testWidgets('of wallet words hide after a minute', (tester) async {
      final conflict = testConflict('w', 'Wallet');
      final words = FieldComparison(
        inItem: testField('w1', FieldKind.walletWords, 'Words'),
        inCopy: testField('w2', FieldKind.walletWords, 'Words'),
        same: false,
      );
      final item = conflict.item.copyWith(id: 'a', fields: [words.inItem!]);
      final copy = conflict.copy.copyWith(
        id: 'a-copy',
        fields: [words.inCopy!],
      );
      fakes.items.seed([item, copy]);
      fakes.conflicts.seed([
        conflict.copyWith(item: item, copy: copy, fields: [words]),
      ]);
      final viewModel = (await tester.runAsync(open))!;
      await viewModel.toggle.execute(words);
      expect(viewModel.revealed(words), isNotNull);
      await tester.pump(ConflictViewModel.wordsVisibleFor);
      expect(viewModel.revealed(words), isNull);
    });
  });
}
