import '../models/day_summary.dart';
import 'dart:math';

List<DaySummary> generateFakeYearData() {
  final List<DaySummary> data = [];
  final now = DateTime.now();
  final random = Random();

  for (int i = 365; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final steps = 2000 + random.nextInt(10000);
    final activeMinutes = 10 + random.nextInt(90);
    final screenMinutes = 60 + random.nextInt(300);
    
    // Simple score calculation logic for fake data
    final score = ((steps / 10000 * 40) + (activeMinutes / 60 * 40) + (max(0, 300 - screenMinutes) / 300 * 20)).clamp(0, 100).toInt();

    data.add(DaySummary(
      date: date,
      steps: steps,
      activeMinutes: activeMinutes,
      screenMinutes: screenMinutes,
      score: score,
    ));
  }
  return data;
}
