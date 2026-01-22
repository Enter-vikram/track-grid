import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import 'activity_ring.dart';
import 'stat_box.dart';

class SummaryCard extends StatelessWidget {
  final DaySummary today;

  const SummaryCard({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              today.score.toString(),
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Color(0xFF238636),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ActivityRing(label: "Steps", value: today.steps, max: 15000, color: const Color(0xFF26A641)),
                ActivityRing(label: "Active", value: today.activeMinutes, max: 180, color: const Color(0xFFFF9500)),
                ActivityRing(label: "Screen", value: today.screenMinutes, max: 480, color: const Color(0xFFFF3B30)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                StatBox("👟 Steps", today.steps.toString()),
                StatBox("🔥 Active", today.activeMinutes.toString()),
                StatBox("📱 Screen", "${today.screenMinutes}m"),
              ],
            )
          ],
        ),
      ),
    );
  }
}
