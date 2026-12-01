import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_brightness/screen_brightness.dart';

/// Screen brightness of this app only (the system setting is untouched):
/// full while a ticket QR is shown, back to normal after.
class ScreenBrightnessService {
  const ScreenBrightnessService();

  Future<void> max() =>
      _safe(() => ScreenBrightness.instance.setApplicationScreenBrightness(1));

  Future<void> restore() =>
      _safe(() => ScreenBrightness.instance.resetApplicationScreenBrightness());

  /// Brightness is a comfort: a failure never breaks the ticket.
  Future<void> _safe(Future<void> Function() body) async {
    try {
      await body();
    } catch (e) {
      developer.log('Screen brightness unavailable', name: 'Ticket', error: e);
    }
  }
}

final screenBrightnessProvider = Provider<ScreenBrightnessService>(
  (ref) => const ScreenBrightnessService(),
);
