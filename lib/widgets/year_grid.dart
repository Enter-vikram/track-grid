import 'dart:math';
import 'package:flutter/material.dart';
import '../models/day_summary.dart';

class YearGrid extends StatefulWidget {
  final List<DaySummary> days;
  final int mode;

  const YearGrid({super.key, required this.days, required this.mode});

  @override
  State<YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<YearGrid> {
  OverlayEntry? _tooltip;

  // Tooltip sizing + padding
  static const double _tooltipWidth = 180;
  static const double _tooltipHeight = 120;
  static const double _gap = 12;

  int _score(DaySummary d) {
    if (widget.mode == 0) return min(100, d.score + 10);
    if (widget.mode == 1) return max(0, 80 - d.score);
    return d.score;
  }

  int _level(int v) {
    if (v > 70) return 4;
    if (v > 45) return 3;
    if (v > 25) return 2;
    if (v > 10) return 1;
    return 0;
  }

  Color _color(int l) => const [
        Color(0xFF161B22),
        Color(0xFF0E4429),
        Color(0xFF006D32),
        Color(0xFF26A641),
        Color(0xFF39D353),
      ][l];

  void _hideTooltip() {
    _tooltip?.remove();
    _tooltip = null;
  }

  void _showTooltip(BuildContext context, Offset pos, DaySummary d) {
    _hideTooltip();

    final screen = MediaQuery.of(context).size;

    double left = pos.dx + _gap;
    double top = pos.dy + _gap;

    // Clamp horizontally
    if (left + _tooltipWidth > screen.width) {
      left = screen.width - _tooltipWidth - _gap;
    }
    if (left < _gap) left = _gap;

    // Clamp vertically
    if (top + _tooltipHeight > screen.height) {
      top = pos.dy - _tooltipHeight - _gap;
    }
    if (top < _gap) top = _gap;

    _tooltip = OverlayEntry(
      builder: (_) => Positioned(
        left: left,
        top: top,
        child: _AnimatedTooltip(
          child: _TooltipContent(d: d),
        ),
      ),
    );

    Overlay.of(context).insert(_tooltip!);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
          itemCount: widget.days.length,
          itemBuilder: (_, i) {
            final d = widget.days[i];
            final s = _score(d);

            return GestureDetector(
              onTapDown: (details) {
                _showTooltip(
                  context,
                  details.globalPosition,
                  d,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: _color(_level(s)),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* -----------------------------
 * Tooltip UI
 * ----------------------------- */

class _TooltipContent extends StatelessWidget {
  final DaySummary d;

  const _TooltipContent({required this.d});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 180,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF30363D)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: DefaultTextStyle(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  d.date.toString().split(' ')[0],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text("Score: ${d.score}"),
                Text("Steps: ${d.steps}"),
                Text("Active: ${d.activeMinutes} min"),
                Text("Screen: ${d.screenMinutes} min"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* -----------------------------
 * Fade + Scale animation
 * ----------------------------- */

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
