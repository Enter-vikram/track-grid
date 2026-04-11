import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import '../core/app_colors.dart';

class YearGrid extends StatefulWidget {
  final List<DaySummary> days;
  final int mode; // 0 = Fitness, 1 = Screen, 2 = Combined

  const YearGrid({
    super.key,
    required this.days,
    required this.mode,
  });

  @override
  State<YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<YearGrid> {
  int? _selectedIndex;
  int? _selectedLegendCell;

  int _score(DaySummary d) => d.score ?? 0;

  int _level(int v) {
    if (v <= 0) return 0;
    if (v > 70) return 3;
    if (v > 45) return 2;
    if (v > 25) return 1;
    return 0;
  }

  Color _cellColor(DaySummary? d) {
    if (d == null || !d.hasAnyData) {
      return AppColors.gridInactive;
    }
    return [
      AppColors.gridInactive,
      AppColors.gridMuted,
      AppColors.gridStandard,
      AppColors.gridHigh,
    ][_level(_score(d))];
  }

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
    final hasAnyData = widget.days.any((d) => d.hasAnyData);
    final selectedDay =
        _selectedIndex != null && _selectedIndex! < widget.days.length
            ? widget.days[_selectedIndex!]
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// YEAR GRID
        SizedBox(
          height: 110,
          child: GridView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 365,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (_, i) {
              final d = i < widget.days.length ? widget.days[i] : null;
              final isSelected = _selectedIndex == i;

              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: Container(
                  decoration: BoxDecoration(
                    color: _cellColor(d),
                    borderRadius: BorderRadius.circular(4),
                    border: isSelected
                        ? Border.all(
                            color: AppColors.primaryText,
                            width: 2,
                          )
                        : null,
                  ),
                ),
              );
            },
          ),
        ),

        /// NO DATA TEXT
        if (!hasAnyData)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              "No data recorded for this period",
              style: TextStyle(
                color: AppColors.mutedText,
                fontSize: 12,
              ),
            ),
          ),

        /// INTENSITY LEGEND
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _selectedLegendCell = _selectedLegendCell == 0 ? null : 0),
                    child: _LegendCell(color: AppColors.gridInactive),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() => _selectedLegendCell = _selectedLegendCell == 1 ? null : 1),
                    child: _LegendCell(color: AppColors.gridMuted),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() => _selectedLegendCell = _selectedLegendCell == 2 ? null : 2),
                    child: _LegendCell(color: AppColors.gridStandard),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() => _selectedLegendCell = _selectedLegendCell == 3 ? null : 3),
                    child: _LegendCell(color: AppColors.gridHigh),
                  ),
                ],
              ),
              if (_selectedLegendCell != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    ["No data", "Low", "Medium", "High"][_selectedLegendCell!],
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),

        

        /// DETAIL CARD BELOW GRID
        if (_selectedIndex != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _TooltipCard(
              index: _selectedIndex!,
              day: selectedDay,
              mode: widget.mode,
            ),
          ),
      ],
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
            style: const TextStyle(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _TooltipCard extends StatelessWidget {
  final DaySummary? day;
  final int index;
  final int mode;

  const _TooltipCard({
    required this.day,
    required this.index,
    required this.mode,
  });

  String _intensityLabel() {
    if (day == null || !day!.hasAnyData) return "No data";
    final score = day!.score ?? 0;
    if (score > 70) return "High";
    if (score > 45) return "Medium";
    if (score > 25) return "Low";
    return "No data";
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = DateTime(now.year, 1, 1).add(Duration(days: index));
    final hasData = day?.hasAnyData ?? false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tooltipSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: AppColors.primaryText,
          fontSize: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date.toString().split(' ')[0],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _intensityLabel(),
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 11,
                ),
              ),
            ),
            const Divider(color: AppColors.divider),
            if (mode == 0) _fitness(hasData),
            if (mode == 1) _screen(hasData),
            if (mode == 2) _combined(hasData),
          ],
        ),
      ),
    );
  }

  Widget _fitness(bool hasData) => Column(
        children: [
          const Text(
            "Fitness",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          _metric("Score", hasData ? day?.score : null),
          _metric("Steps", hasData ? day?.steps : null),
          _metric("Distance", hasData ? day?.distance : null, suffix: " m"),
          _metric("Active Minutes", hasData ? day?.activeMinutes : null),
          _metric("Pace (Avg Pace)", hasData ? day?.pace : null, suffix: " min/km"),
          _metric("Streak", null),
        ],
      );

  Widget _screen(bool hasData) => Column(
        children: [
          const Text(
            "Screen",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          _metric("Total Screen Time", hasData ? day?.screenMinutes : null, suffix: " min"),
          _metric("Unlock Count", hasData ? day?.unlocks : null),
          _metric("Average Session Length", hasData ? day?.sessionLength : null, suffix: " min"),
          _metric("Pickups per hour", null),
          _metric("Top App", null),
          _metric("Peak Usage Window", null),
        ],
      );

  Widget _combined(bool hasData) => Column(
        children: [
          const Text(
            "Combined",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          _metric("Score", hasData ? day?.score : null),
          _metric("Steps", hasData ? day?.steps : null),
          _metric("Active", hasData ? day?.activeMinutes : null),
          _metric("Screen", hasData ? day?.screenMinutes : null, suffix: " min"),
          _metric("Unlocks", hasData ? day?.unlocks : null),
          _metric("Streak", null),
        ],
      );

  Widget _metric(String label, dynamic value, {String suffix = ""}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedText)),
          Text(
            value != null ? "$value$suffix" : "—",
            style: TextStyle(
              color: value != null
                  ? AppColors.primaryText
                  : AppColors.mutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}