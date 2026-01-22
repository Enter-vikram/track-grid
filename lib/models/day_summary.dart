class DaySummary {
  final DateTime date;
  final int steps;
  final int activeMinutes;
  final int screenMinutes;
  final int score;

  DaySummary({
    required this.date,
    required this.steps,
    required this.activeMinutes,
    required this.screenMinutes,
    required this.score,
  });
}
