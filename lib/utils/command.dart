import 'package:flutter/foundation.dart';

import 'result.dart';

/// A user action of a view model that can take time and fail.
///
/// Tells its listeners when it starts and ends. Running it again while it
/// runs does nothing. Call [clearResult] once an outcome was handled.
abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  bool _disposed = false;
  Result<T>? _result;

  bool get running => _running;

  /// Of the last run. Null while it runs and after [clearResult].
  Result<T>? get result => _result;

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<void> _execute(Future<Result<T>> Function() action) async {
    if (_running || _disposed) return;
    _running = true;
    _result = null;
    notifyListeners();
    try {
      final result = await action();
      if (!_disposed) _result = result;
    } finally {
      _running = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _result = null;
    super.dispose();
  }
}

/// A [Command] without an argument.
class Command0<T> extends Command<T> {
  Command0(this._action);

  final Future<Result<T>> Function() _action;

  Future<void> execute() => _execute(_action);
}

/// A [Command] with one argument.
class Command1<T, A> extends Command<T> {
  Command1(this._action);

  final Future<Result<T>> Function(A) _action;

  Future<void> execute(A argument) => _execute(() => _action(argument));
}
