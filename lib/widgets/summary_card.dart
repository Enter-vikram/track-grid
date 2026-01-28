import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import '../core/app_colors.dart';

class SummaryCard extends StatelessWidget {
  final DaySummary today;

  const SummaryCard({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    final score = today.score ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Text(
            "$score",
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppColors.gridHigh,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSimpleStat("Steps", "${today.steps ?? 0}"),
              _buildSimpleStat("Active", "${today.activeMinutes ?? 0}"),
              _buildSimpleStat("Screen", "${today.screenMinutes ?? 0}"),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(child: _buildMiniCard("👟 Steps", "${today.steps ?? 0}")),
              const SizedBox(width: 12),
              Expanded(child: _buildMiniCard("🔥 Active", "${today.activeMinutes ?? 0}")),
              const SizedBox(width: 12),
              Expanded(child: _buildMiniCard("📱 Screen", "${today.screenMinutes ?? 0}m")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.primaryText, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
