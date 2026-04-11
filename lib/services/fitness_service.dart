import 'package:flutter/services.dart';
import 'package:health/health.dart';
import 'package:geolocator/geolocator.dart';

import '../models/day_summary.dart';
import '../core/activity_score.dart';

class FitnessService {
  static const MethodChannel _channel = MethodChannel('track_grid/health');
  static final Health _health = Health();

  static Future<List<DaySummary>> loadFitnessDays() async {
    try {
      // Request Health Connect permissions
      final types = [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.DISTANCE_DELTA,
        HealthDataType.HEART_RATE,
      ];
      
      final permissions = [
        HealthDataAccess.READ,
        HealthDataAccess.READ,
        HealthDataAccess.READ,
        HealthDataAccess.READ,
      ];
      
      bool requested = await _health.requestAuthorization(types, permissions: permissions);
      
      if (!requested) {
        return [];
      }

      // Get data for the last 30 days
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      
      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        types: types,
        startTime: thirtyDaysAgo,
        endTime: now,
      );

      // Group by day and create DaySummary objects
      Map<String, DaySummary> dayMap = {};
      
      for (var point in healthData) {
        final dateKey = '${point.dateFrom.year}-${point.dateFrom.month}-${point.dateFrom.day}';
        
        if (!dayMap.containsKey(dateKey)) {
          dayMap[dateKey] = DaySummary(
            date: DateTime(point.dateFrom.year, point.dateFrom.month, point.dateFrom.day),
          );
        }
        
        final day = dayMap[dateKey]!;
        
        switch (point.type) {
          case HealthDataType.STEPS:
            dayMap[dateKey] = DaySummary(
              date: day.date,
              steps: (point.value as NumericHealthValue).numericValue.toInt(),
              activeMinutes: day.activeMinutes,
              distance: day.distance,
              pace: day.pace,
              screenMinutes: day.screenMinutes,
              unlocks: day.unlocks,
              sessionLength: day.sessionLength,
              score: day.score,
            );
            break;
          case HealthDataType.ACTIVE_ENERGY_BURNED:
            // Convert calories to active minutes (rough estimate)
            final calories = (point.value as NumericHealthValue).numericValue;
            final activeMinutes = (calories / 5).round(); // ~5 cal/min
            dayMap[dateKey] = DaySummary(
              date: day.date,
              steps: day.steps,
              activeMinutes: activeMinutes,
              distance: day.distance,
              pace: day.pace,
              screenMinutes: day.screenMinutes,
              unlocks: day.unlocks,
              sessionLength: day.sessionLength,
              score: day.score,
            );
            break;
          case HealthDataType.DISTANCE_DELTA:
            dayMap[dateKey] = DaySummary(
              date: day.date,
              steps: day.steps,
              activeMinutes: day.activeMinutes,
              distance: (point.value as NumericHealthValue).numericValue.toInt(),
              pace: day.pace,
              screenMinutes: day.screenMinutes,
              unlocks: day.unlocks,
              sessionLength: day.sessionLength,
              score: day.score,
            );
            break;
          default:
            break;
        }
      }
      
      // Calculate scores for each day
      final days = dayMap.values.map((day) {
        final score = calculateDailyScore(
          steps: day.steps ?? 0,
          activeMinutes: day.activeMinutes ?? 0,
          screenMinutes: day.screenMinutes ?? 0,
        );
        
        return DaySummary(
          date: day.date,
          steps: day.steps,
          activeMinutes: day.activeMinutes,
          distance: day.distance,
          pace: day.pace,
          screenMinutes: day.screenMinutes,
          unlocks: day.unlocks,
          sessionLength: day.sessionLength,
          score: score,
        );
      }).toList();
      
      days.sort((a, b) => a.date.compareTo(b.date));
      return days;
      
    } catch (e) {
      return [];
    }
  }

  static Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }
}
