import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import '../core/app_colors.dart';

class SummaryCard extends StatelessWidget {
  final DaySummary today;

  const SummaryCard({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    final score = today.score ?? 0;
    final hasFitnessData = today.hasFitnessData;
    final hasScreenData = today.hasScreenData;
    final hasActivityData = today.activeMinutes != null;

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
          // Large score number
          Text(
            "$score",
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: AppColors.gridHigh,
            ),
          ),
          const SizedBox(height: 24),
          
          // Three column stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat("Steps", hasFitnessData ? "${today.steps ?? 0}" : "0"),
              _buildStat("Active", hasActivityData ? "${today.activeMinutes ?? 0}" : "0"),
              _buildStat("Screen", hasScreenData ? "${today.screenMinutes ?? 0}" : "0"),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Mini cards row
          Row(
            children: [
              Expanded(child: _buildMiniCard("👟 Steps", hasFitnessData ? "${today.steps ?? 0}" : "0")),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniCard("🔥 Active", hasActivityData ? "${today.activeMinutes ?? 0}" : "0")),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniCard("📱 Screen", hasScreenData ? "${today.screenMinutes ?? 0}m" : "0m")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedText, 
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primaryText, 
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}