import 'package:flutter/services.dart';

import '../models/day_summary.dart';
import '../core/activity_score.dart';

class ScreenTimeService {
  static const MethodChannel _channel =
      MethodChannel('track_grid/usage');

  /// Injects REAL screen time for today into existing fitness days
  static Future<List<DaySummary>> loadScreenTimeDays(
    List<DaySummary> fitnessDays,
  ) async {
    Map<String, dynamic> usage;

    try {
      final result =
          await _channel.invokeMethod<Map>('getScreenTimeData');

      usage = {
        'totalMinutes': result?['totalMinutes'] ?? 0,
      };
    } catch (_) {
      usage = {'totalMinutes': 0};
    }

    final today = DateTime.now();
    final todayKey = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return fitnessDays.map((day) {
      final isToday = day.date.year == todayKey.year &&
          day.date.month == todayKey.month &&
          day.date.day == todayKey.day;

      final screenMinutes =
          isToday ? usage['totalMinutes'] as int : 0;

      final score = calculateDailyScore(
        steps: day.steps,
        activeMinutes: day.activeMinutes,
        screenMinutes: screenMinutes,
      );

      return DaySummary(
        date: day.date,
        steps: day.steps,
        activeMinutes: day.activeMinutes,
        screenMinutes: screenMinutes,
        score: score,
      );
    }).toList();
  }
}
