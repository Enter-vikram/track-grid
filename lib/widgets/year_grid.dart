import 'dart:math';
import 'package:flutter/material.dart';
import '../models/day_summary.dart';
import '../core/app_colors.dart';

class YearGrid extends StatefulWidget {
  final List<DaySummary> days;
  final int mode;

  const YearGrid({super.key, required this.days, required this.mode});

  @override
  State<YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<YearGrid> {
  OverlayEntry? _tooltip;
  int? _selectedIdx;

  static const double _tooltipWidth = 200;
  static const double _tooltipHeight = 140;
  static const double _gap = 12;

  int _score(DaySummary d) {
    if (widget.mode == 0) return d.score ?? 0;
    if (widget.mode == 1) return d.score ?? 0;
    return d.score ?? 0;
  }

  int _level(int v) {
    if (v == 0) return 0;
    if (v > 70) return 3;
    if (v > 45) return 2;
    if (v > 25) return 1;
    return 0;
  }

  Color _color(int l, bool hasData) => [
        AppColors.gridInactive,
        AppColors.gridMuted,
        AppColors.gridStandard,
        AppColors.gridHigh,
      ][hasData ? l : 0];

  void _hideTooltip() {
    _tooltip?.remove();
    _tooltip = null;
    setState(() => _selectedIdx = null);
  }

  void _showTooltip(BuildContext context, Offset pos, DaySummary d, int index) {
    if (!d.hasAnyData) return; // No data = no interaction.
    _hideTooltip();
    setState(() => _selectedIdx = index);

    final screen = MediaQuery.of(context).size;
    double left = pos.dx + _gap;
    double top = pos.dy + _gap;

    if (left + _tooltipWidth > screen.width) {
      left = screen.width - _tooltipWidth - _gap;
    }
    if (left < _gap) left = _gap;

    if (top + _tooltipHeight > screen.height) {
      top = pos.dy - _tooltipHeight - _gap;
    }
    if (top < _gap) top = _gap;

    _tooltip = OverlayEntry(
      builder: (_) => Positioned(
        left: left,
        top: top,
        child: _AnimatedTooltip(
          child: _TooltipContent(d: d, mode: widget.mode),
        ),
      ),
    );

    Overlay.of(context).insert(_tooltip!);
  }

  @override
  Widget build(BuildContext context) {
    // Compliance: Strictly inactive cells and optional text if no data exists.
    final hasData = widget.days.isNotEmpty && widget.days.any((d) => d.hasAnyData);
    
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _hideTooltip,
          child: SizedBox(
            height: 110,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: 365,
              itemBuilder: (_, i) {
                final d = (widget.days.isNotEmpty && i < widget.days.length) ? widget.days[i] : null;
                final s = d != null ? _score(d) : 0;
                final isSelected = _selectedIdx == i;
                final cellHasData = d?.hasAnyData ?? false;

                return GestureDetector(
                  onTapDown: (details) {
                    if (cellHasData) {
                      _showTooltip(context, details.globalPosition, d!, i);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _color(_level(s), cellHasData),
                      borderRadius: BorderRadius.circular(4),
                      border: isSelected && cellHasData
                          ? Border.all(color: AppColors.primaryText, width: 2)
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (!hasData)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              "No data recorded for this period",
              style: TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _TooltipContent extends StatelessWidget {
  final DaySummary d;
  final int mode;

  const _TooltipContent({required this.d, required this.mode});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 220,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.tooltipSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: DefaultTextStyle(
            style: const TextStyle(color: AppColors.primaryText, fontSize: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  d.date.toString().split(' ')[0],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                const Divider(color: AppColors.divider),
                if (mode == 0) ...[
                  // Fitness Tab
                  _buildMetric("Score", d.score),
                  _buildMetric("Steps", d.steps),
                  _buildMetric("Active Minutes", d.activeMinutes),
                  _buildMetric("Distance", d.distance, suffix: "m"),
                  _buildMetric("Avg Pace", d.pace, suffix: " min/km"),
                ],
                if (mode == 1) ...[
                  // Screen Tab
                  _buildMetric("Screen Time", d.screenMinutes, suffix: " min"),
                  _buildMetric("Unlocks", d.unlocks),
                  _buildMetric("Avg Session", d.sessionLength, suffix: " min"),
                ],
                if (mode == 2) ...[
                  // Combined Tab
                  _buildMetric("Score", d.score),
                  _buildMetric("Steps", d.steps),
                  _buildMetric("Screen Time", d.screenMinutes, suffix: " min"),
                  _buildLabel("Fitness", d.hasFitnessData ? "Recorded" : "Fitness data unavailable"),
                  _buildLabel("Screen", d.hasScreenData ? "Recorded" : "Screen data unavailable"),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(String label, dynamic value, {String suffix = ""}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
          Text(
            "${value ?? 'Not recorded'}$suffix",
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        "$label: $status",
        style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
      ),
    );
  }
}



class _AnimatedTooltip extends StatefulWidget {
  final Widget child;
  const _AnimatedTooltip({required this.child});
  @override
  State<_AnimatedTooltip> createState() => _AnimatedTooltipState();
}

class _AnimatedTooltipState extends State<_AnimatedTooltip> {
  bool _visible = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: AnimatedScale(
        scale: _visible ? 1 : 0.95,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
