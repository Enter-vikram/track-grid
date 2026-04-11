import '../models/day_summary.dart';
import '../core/activity_score.dart';

class ScreenTimeService {
  static Future<List<DaySummary>> loadScreenTimeDays(
    List<DaySummary> fitnessDays,
  ) async {
    // Screen time tracking temporarily disabled
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);

    if (fitnessDays.isEmpty) {
      return [DaySummary(
        date: todayKey,
        screenMinutes: 0,
        unlocks: 0,
        sessionLength: 0,
        score: 0,
      )];
    }

    return fitnessDays.map((day) {
      final score = calculateDailyScore(
        steps: day.steps ?? 0,
        activeMinutes: day.activeMinutes ?? 0,
        screenMinutes: day.screenMinutes ?? 0,
      );

      return DaySummary(
        date: day.date,
        steps: day.steps,
        activeMinutes: day.activeMinutes,
        screenMinutes: day.screenMinutes ?? 0,
        unlocks: day.unlocks ?? 0,
        sessionLength: day.sessionLength ?? 0,
        score: score,
        distance: day.distance,
        pace: day.pace,
      );
    }).toList();
  }
}