import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  static const MethodChannel _channel = MethodChannel('track_grid/permissions');

  static Future<bool> hasFitnessPermission() async {
    try {
      final activityStatus = await Permission.activityRecognition.status;
      final locationStatus = await Permission.location.status;
      return activityStatus.isGranted && locationStatus.isGranted;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasUsagePermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasUsagePermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> requestFitnessPermission() async {
    try {
      // Request activity recognition
      final activityStatus = await Permission.activityRecognition.request();
      
      // Request location for GPS tracking
      final locationStatus = await Permission.location.request();
      
      // Request sensors for heart rate, etc.
      final sensorsStatus = await Permission.sensors.request();
      
      return activityStatus.isGranted && locationStatus.isGranted;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> requestUsagePermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestUsagePermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasLocationPermission() async {
    return await Geolocator.checkPermission() != LocationPermission.denied;
  }

  static Future<bool> requestLocationPermission() async {
    final permission = await Geolocator.requestPermission();
    return permission != LocationPermission.denied;
  }
}