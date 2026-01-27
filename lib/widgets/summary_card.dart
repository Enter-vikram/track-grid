import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import 'activity_ring.dart';
import 'stat_box.dart';

class SummaryCard extends StatelessWidget {
  final DaySummary today;

  const SummaryCard({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    // Logic for streak: balance fitness (score > 50) and screen (< 300)
    final score = today.score ?? 0;
    final screenMinutes = today.screenMinutes ?? 0;
    final isBalanced = score > 50 && screenMinutes < 300;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Daily Balance Streak",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    Text(
                      "🔥 7 days",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isBalanced ? const Color(0xFFFF9500) : Colors.grey,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isBalanced ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isBalanced ? "Balanced" : "Unbalanced",
                    style: TextStyle(
                      color: isBalanced ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ActivityRing(label: "Steps", value: today.steps ?? 0, max: 15000, color: const Color(0xFFFF9500)),
                ActivityRing(label: "Active", value: today.activeMinutes ?? 0, max: 180, color: Colors.green),
                ActivityRing(label: "Screen", value: today.screenMinutes ?? 0, max: 480, color: Colors.white),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                StatBox("👟 Steps", (today.steps ?? 0).toString()),
                StatBox("🔥 Active", (today.activeMinutes ?? 0).toString()),
                StatBox("📱 Screen", "${today.screenMinutes ?? 0}m"),
              ],
            )
          ],
        ),
      ),
    );
  }
}
