import 'package:flutter/foundation.dart';

/// Where the checkout server (`npm start` in the repo root) is reachable from
/// the emulator. Override with `--dart-define=CHECKOUT_URL=http://host:port`.
String checkoutBaseUrl() {
  const override = String.fromEnvironment('CHECKOUT_URL');
  if (override.isNotEmpty) return override;
  // The Android emulator reaches the host machine via 10.0.2.2;
  // the iOS simulator shares the Mac's network, so localhost works.
  return defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';
}
