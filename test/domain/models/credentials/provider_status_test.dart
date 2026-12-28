import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';

void main() {
  test('is on only if everything that is supported is on', () {
    ProviderState state(
      bool passwords,
      bool passkeys, {
      bool supported = true,
    }) => ProviderStatus(
      supported: true,
      passwordsEnabled: passwords,
      passkeysEnabled: passkeys,
      passkeysSupported: supported,
    ).state;

    expect(state(true, true), ProviderState.on);
    expect(state(true, false), ProviderState.partly);
    expect(state(false, true), ProviderState.partly);
    expect(state(false, false), ProviderState.off);
    expect(state(true, false, supported: false), ProviderState.on);
    expect(state(false, false, supported: false), ProviderState.off);
  });

  test('is too old only if the system says so and supports nothing', () {
    expect(const ProviderStatus().isSystemTooOld, isFalse);
    expect(
      const ProviderStatus(outdatedSystem: '10').isSystemTooOld,
      isTrue,
    );
    expect(
      const ProviderStatus(
        supported: true,
        outdatedSystem: '13',
      ).isSystemTooOld,
      isFalse,
    );
  });
}
