import '../models/day_summary.dart';
import '../core/activity_score.dart';

List<DaySummary> generateFakeYearData() {
  final now = DateTime.now();

  return List.generate(365, (i) {
    final date = now.subtract(Duration(days: 364 - i));

    final steps = 3000 + (i % 12000);
    final activeMinutes = i % 90;
    final screenMinutes = 120 + (i % 300);

    final score = calculateDailyScore(
      steps: steps,
      activeMinutes: activeMinutes,
      screenMinutes: screenMinutes,
    );

    return DaySummary(
      date: date,
      steps: steps,
      activeMinutes: activeMinutes,
      screenMinutes: screenMinutes,
      score: score,
    );
  });
}
