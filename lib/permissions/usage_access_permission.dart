import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class UsageAccessPermission {
  static const MethodChannel _channel =
      MethodChannel('track_grid/usage_access');

  static Future<void> openSettings() async {
    if (kIsWeb) return;

    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } catch (_) {
      // Android sometimes fails silently; do not crash
    }
  }
}
