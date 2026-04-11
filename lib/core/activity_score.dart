int? calculateDailyScore({
  required int steps,
  required int activeMinutes,
  required int screenMinutes,
}) {
  // Only calculate score if we have some data
  if (steps == 0 && activeMinutes == 0 && screenMinutes == 0) {
    return null;
  }

  int fitnessScore = 0;

  // Fitness contribution
  fitnessScore += (steps / 100).floor(); // 10,000 steps = 100 pts
  fitnessScore += activeMinutes * 2;     // intensity matters

  // Screen time penalty
  int screenPenalty = (screenMinutes / 5).floor(); // every 5 min hurts

  int score = fitnessScore - screenPenalty;

  // Clamp
  if (score < 0) return 0;
  if (score > 100) return 100;
  return score;
}
