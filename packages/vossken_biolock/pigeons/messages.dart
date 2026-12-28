// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_biolock',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/biolock/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.biolock'),
    swiftOut:
        'darwin/vossken_biolock/Sources/vossken_biolock/Messages.g.swift',
  ),
)
enum AvailabilityMessage { available, notEnrolled, unavailable }

enum KindMessage { fingerprint, face, faceId, touchId, other }

class SupportMessage {
  SupportMessage({required this.availability, required this.kind});

  AvailabilityMessage availability;
  KindMessage kind;
}

class PromptMessage {
  PromptMessage({
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.cancel,
    required this.fallback,
  });

  String title;
  String subtitle;
  String reason;
  String cancel;
  String fallback;
}

/// Fails with the name of a `BiolockErrorCode`, without details.
@HostApi()
abstract class BiolockHostApi {
  @async
  SupportMessage support();

  @async
  bool isEnabled(String account);

  @async
  void enable(
    String account,
    Uint8List secret,
    String binding,
    PromptMessage prompt,
  );

  @async
  Uint8List unlock(String account, String binding, PromptMessage prompt);

  @async
  void disable(String account);

  int bootTimeMillis();
}
