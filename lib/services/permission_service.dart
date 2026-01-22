import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> requestActivityPermission() async {
    final status = await Permission.activityRecognition.status;

    if (status.isGranted) return true;

    final result = await Permission.activityRecognition.request();
    return result.isGranted;
  }

  static Future<bool> hasUsageAccess() async {
    return await Permission.systemAlertWindow.isGranted;
  }
}
