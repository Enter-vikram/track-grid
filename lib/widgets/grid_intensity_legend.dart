import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class GridIntensityLegend extends StatelessWidget {
  const GridIntensityLegend({super.key});

  void _showLegendInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primaryCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(18),
        child: DefaultTextStyle(
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 13,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _LegendRow(
                color: AppColors.gridInactive,
                label: "No data",
                desc: "No activity",
              ),
              _LegendRow(
                color: AppColors.gridMuted,
                label: "Low",
                desc: "Limited",
              ),
              _LegendRow(
                color: AppColors.gridStandard,
                label: "Medium",
                desc: "Moderate",
              ),
              _LegendRow(
                color: AppColors.gridHigh,
                label: "High",
                desc: "Strong",
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLegendInfo(context),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Wrap(
          spacing: 4,
          children: const [
            _LegendCell(color: AppColors.gridInactive),
            _LegendCell(color: AppColors.gridMuted),
            _LegendCell(color: AppColors.gridStandard),
            _LegendCell(color: AppColors.gridHigh),
          ],
        ),
      ),
    );
  }
}

class _LegendCell extends StatelessWidget {
  final Color color;
  const _LegendCell({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String desc;

  const _LegendRow({
    required this.color,
    required this.label,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            "— $desc",
            style: const TextStyle(
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}