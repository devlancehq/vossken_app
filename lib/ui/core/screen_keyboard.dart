import 'package:flutter/foundation.dart';

/// Whether typing opens a keyboard that covers part of the screen.
bool get hasScreenKeyboard => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => true,
  _ => false,
};
