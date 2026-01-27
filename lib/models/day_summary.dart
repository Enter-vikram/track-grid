class DaySummary {
  final DateTime date;
  final int? steps;
  final int? activeMinutes;
  final int? screenMinutes;
  final int? score;
  final int? distance; // in meters
  final double? pace; // min/km
  final int? unlocks;
  final int? sessionLength; // minutes

  DaySummary({
    required this.date,
    this.steps,
    this.activeMinutes,
    this.screenMinutes,
    this.score,
    this.distance,
    this.pace,
    this.unlocks,
    this.sessionLength,
  });

  bool get hasFitnessData => steps != null || activeMinutes != null || distance != null;
  bool get hasScreenData => screenMinutes != null || unlocks != null;
  bool get hasAnyData => hasFitnessData || hasScreenData;
}
