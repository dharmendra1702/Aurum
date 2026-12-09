import 'package:flutter/services.dart';

/// Hides the app from the recent-apps list and blocks screenshots (Android).
class ScreenSecure {
  static const _ch = MethodChannel('aurum/secure');

  static Future<void> set(bool on) async {
    try {
      await _ch.invokeMethod('setSecure', {'on': on});
    } catch (_) {}
  }
}
