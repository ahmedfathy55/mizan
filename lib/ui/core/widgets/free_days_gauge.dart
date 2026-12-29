import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/mizan_theme.dart';

class FreeDaysGauge extends StatelessWidget {
  const FreeDaysGauge({
    super.key,
    required this.remaining,
    required this.total,
    required this.label,
    this.size = 156,
  });

  final int remaining;
  final int total;
  final String label;
  final double size;

  Color _ringColor() {
    if (remaining <= 5) return MizanColors.rose;
    if (remaining <= 12) return MizanColors.gold;
    return MizanColors.emerald;
  }

  @override
  Widget build(BuildContext context) {
    final safeTotal = math.max(1, total);
    final ratio = (remaining / safeTotal).clamp(0.0, 1.0);
    final color = _ringColor();

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(ratio: ratio, activeColor: color),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$remaining',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontFeatures: MizanTheme.tabularNumbers,
                ),
              ),
              Text(
                '/ $total',
                style: TextStyle(
                  fontSize: 13,
                  color: MizanColors.textSecondary,
                  fontFeatures: MizanTheme.tabularNumbers,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: MizanColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.ratio, required this.activeColor});

  final double ratio;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 14) / 2;

    final trackPaint = Paint()
      ..color = MizanColors.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ratio,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.ratio != ratio || oldDelegate.activeColor != activeColor;
}
