import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/vault/vault_state.dart';
import '../../../domain/use_cases/app/app_start_use_case.dart';
import '../../../utils/command.dart';

/// Starts the app. Once the vault's state is known, the router moves on.
class StartViewModel extends ChangeNotifier {
  StartViewModel({required AppStartUseCase appStartUseCase}) {
    start = Command0(appStartUseCase.start);
    unawaited(start.execute());
  }

  late final Command0<VaultState> start;

  @override
  void dispose() {
    start.dispose();
    super.dispose();
  }
}
