import 'package:flutter/services.dart';

import '../models/day_summary.dart';
import '../core/activity_score.dart';

class FitnessService {
  static const MethodChannel _channel =
      MethodChannel('track_grid/health');

  /// Loads real fitness data from Android (Health Connect)
  /// and converts it into DaySummary objects.
  static Future<List<DaySummary>> loadFitnessDays() async {
    final List<dynamic> raw =
        await _channel.invokeMethod('getFitnessData');

    return raw.map<DaySummary>((dynamic d) {
      final map = d as Map;

      final date =
          DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);

      final steps = map['steps'] as int;
      final activeMinutes = map['activeMinutes'] as int;

      final score = calculateDailyScore(
        steps: steps,
        activeMinutes: activeMinutes,
        screenMinutes: 0, // Step 6 will replace this
      );

      return DaySummary(
        date: date,
        steps: steps,
        activeMinutes: activeMinutes,
        screenMinutes: 0,
        score: score,
      );
    }).toList();
  }
}
