import 'package:flutter/services.dart';

class UsageAccessService {
  static const _channel = MethodChannel('track_grid/usage_access');

  static Future<void> openUsageAccessSettings() async {
    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } catch (e) {
      // Android can fail silently here; don't crash the app
    }
  }
}
