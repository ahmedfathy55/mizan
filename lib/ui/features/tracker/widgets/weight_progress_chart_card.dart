import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/models/member_profile.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../app_shell/view_models/mizan_view_model.dart';

class WeightProgressChartCard extends StatefulWidget {
  const WeightProgressChartCard({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<WeightProgressChartCard> createState() =>
      _WeightProgressChartCardState();
}

class _WeightProgressChartCardState extends State<WeightProgressChartCard> {
  bool _showAllMembers = false;

  List<Color> _memberColors() => [
    MizanColors.emeraldLight,
    MizanColors.goldLight,
    MizanColors.sky,
    MizanColors.rose,
    MizanColors.championPurple,
    MizanColors.teal,
    const Color(0xFFFB923C), // orange
    const Color(0xFF818CF8), // indigo
  ];

  List<_WeightPoint> _extractPoints(MemberProfile m) {
    final weightLogs = m.logs
        .where((l) => l.type == LogEntryType.weight && l.weight != null)
        .toList()
      ..sort((a, b) {
        final dateCmp = a.date.compareTo(b.date);
        if (dateCmp != 0) return dateCmp;
        return a.createdAt.compareTo(b.createdAt);
      });

    final pts = <_WeightPoint>[];
    final joinedDt = DateTime.tryParse(m.joinedAt) ?? DateTime.now();

    if (weightLogs.isEmpty) {
      pts.add(
        _WeightPoint(
          timestamp: joinedDt.millisecondsSinceEpoch,
          dateIso: m.joinedAt,
          weightKg: m.currentWeight,
        ),
      );
      return pts;
    }

    // Include starting weight point if earliest weigh-in is on a later day
    final firstLog = weightLogs.first;
    final firstDt = DateTime.tryParse(firstLog.date);
    if (firstDt != null && firstDt.isAfter(joinedDt)) {
      pts.add(
        _WeightPoint(
          timestamp: joinedDt.millisecondsSinceEpoch,
          dateIso: m.joinedAt,
          weightKg: m.startWeight,
        ),
      );
    }

    for (final l in weightLogs) {
      final dt = DateTime.tryParse(l.date);
      final ts = dt != null
          ? dt.millisecondsSinceEpoch + (l.createdAt % 86400000)
          : l.createdAt;
      pts.add(
        _WeightPoint(
          timestamp: ts,
          dateIso: l.date,
          weightKg: l.weight!,
        ),
      );
    }
    return pts;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final current = vm.currentMember;
    if (current == null) return const SizedBox.shrink();

    final palette = _memberColors();
    final membersToPlot = _showAllMembers ? vm.group.members : [current];

    final seriesList = <_WeightSeries>[];
    for (var i = 0; i < membersToPlot.length; i++) {
      final m = membersToPlot[i];
      final isMe = m.id == current.id;
      final color = isMe
          ? MizanColors.emeraldLight
          : palette[(i + 1) % palette.length];
      seriesList.add(
        _WeightSeries(
          memberId: m.id,
          label: m.localizedName(vm.locale),
          color: color,
          isCurrentUser: isMe,
          latestWeightKg: m.currentWeight,
          points: _extractPoints(m),
        ),
      );
    }

    // Put current user last so their curve renders on top in All-Members mode
    seriesList.sort((a, b) {
      if (a.isCurrentUser == b.isCurrentUser) return 0;
      return a.isCurrentUser ? 1 : -1;
    });

    final myPointsCount = seriesList
        .where((sr) => sr.isCurrentUser)
        .map((sr) => sr.points.length)
        .firstOrNull ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MizanColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: MizanColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: MizanColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.show_chart_rounded,
                  color: MizanColors.emeraldLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.weightChartTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _showAllMembers
                          ? s.weightChartAllSubtitle
                          : s.weightChartMeSubtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: MizanColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment<bool>(
                value: false,
                label: Text(s.weightChartMeOnly),
                icon: const Icon(Icons.person_rounded, size: 16),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text(s.weightChartWholeGroup),
                icon: const Icon(Icons.groups_rounded, size: 16),
              ),
            ],
            selected: {_showAllMembers},
            onSelectionChanged: (val) =>
                setState(() => _showAllMembers = val.first),
          ),
          const SizedBox(height: 14),
          Container(
            height: 215,
            padding: const EdgeInsets.fromLTRB(6, 12, 12, 8),
            decoration: BoxDecoration(
              color: MizanColors.surfaceInset,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: MizanColors.borderSubtle),
            ),
            child: Directionality(
              // Always draw time progressing cleanly left -> right
              textDirection: TextDirection.ltr,
              child: CustomPaint(
                size: Size.infinite,
                painter: _WeightCurvePainter(
                  seriesList: seriesList,
                  targetWeightKg: _showAllMembers ? null : current.targetWeight,
                  unit: vm.group.weightUnit,
                  gridColor: MizanColors.borderSubtle,
                  labelColor: MizanColors.textSecondary,
                  goalColor: MizanColors.goldLight,
                  surfaceColor: MizanColors.surfaceInset,
                  goalLabelPrefix: s.weightChartGoalLineLabel,
                ),
              ),
            ),
          ),
          if (!_showAllMembers && myPointsCount <= 1) ...[
            const SizedBox(height: 8),
            Text(
              s.weightChartNeedMoreLogs,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: MizanColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final sr in seriesList)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: sr.color.withValues(
                      alpha: sr.isCurrentUser ? 0.16 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: sr.color.withValues(
                        alpha: sr.isCurrentUser ? 0.65 : 0.35,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: sr.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${sr.label}${sr.isCurrentUser && _showAllMembers ? ' (${s.weightChartYouTag})' : ''} · ${StatsCalculator.formatWeight(sr.latestWeightKg, vm.group.weightUnit)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: sr.isCurrentUser
                              ? FontWeight.w800
                              : FontWeight.w600,
                          fontFeatures: MizanTheme.tabularNumbers,
                        ),
                      ),
                    ],
                  ),
                ),
              if (!_showAllMembers)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: MizanColors.goldSoft,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: MizanColors.gold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flag_rounded,
                        size: 13,
                        color: MizanColors.goldLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${s.weightChartGoalLineLabel}: ${StatsCalculator.formatWeight(current.targetWeight, vm.group.weightUnit)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: MizanColors.goldLight,
                          fontFeatures: MizanTheme.tabularNumbers,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeightPoint {
  const _WeightPoint({
    required this.timestamp,
    required this.dateIso,
    required this.weightKg,
  });

  final int timestamp;
  final String dateIso;
  final double weightKg;
}

class _WeightSeries {
  const _WeightSeries({
    required this.memberId,
    required this.label,
    required this.color,
    required this.isCurrentUser,
    required this.latestWeightKg,
    required this.points,
  });

  final String memberId;
  final String label;
  final Color color;
  final bool isCurrentUser;
  final double latestWeightKg;
  final List<_WeightPoint> points;
}

class _WeightCurvePainter extends CustomPainter {
  const _WeightCurvePainter({
    required this.seriesList,
    required this.targetWeightKg,
    required this.unit,
    required this.gridColor,
    required this.labelColor,
    required this.goalColor,
    required this.surfaceColor,
    required this.goalLabelPrefix,
  });

  final List<_WeightSeries> seriesList;
  final double? targetWeightKg;
  final WeightUnit unit;
  final Color gridColor;
  final Color labelColor;
  final Color goalColor;
  final Color surfaceColor;
  final String goalLabelPrefix;

  double _displayVal(double kg) => unit == WeightUnit.lb ? kg * 2.20462 : kg;

  String _shortDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}';
    }
    return iso;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final allPoints = [for (final s in seriesList) ...s.points];
    if (allPoints.isEmpty) return;

    const leftPad = 42.0;
    const rightPad = 12.0;
    const topPad = 14.0;
    const bottomPad = 24.0;
    final plotRect = Rect.fromLTRB(
      leftPad,
      topPad,
      math.max(leftPad + 10, size.width - rightPad),
      math.max(topPad + 10, size.height - bottomPad),
    );

    // Compute Y bounds
    var minW = allPoints.map((p) => _displayVal(p.weightKg)).reduce(math.min);
    var maxW = allPoints.map((p) => _displayVal(p.weightKg)).reduce(math.max);
    if (targetWeightKg != null) {
      final goalV = _displayVal(targetWeightKg!);
      minW = math.min(minW, goalV);
      maxW = math.max(maxW, goalV);
    }
    final rawSpan = (maxW - minW).abs();
    final padW = math.max(1.2, rawSpan * 0.16);
    minW = (minW - padW).clamp(0.0, double.infinity);
    maxW = maxW + padW;
    final ySpan = math.max(1.0, maxW - minW);

    // Compute X bounds
    final minTs = allPoints.map((p) => p.timestamp).reduce(math.min);
    final maxTs = allPoints.map((p) => p.timestamp).reduce(math.max);
    final tsSpan = maxTs - minTs;

    double mapY(double kg) {
      final v = _displayVal(kg);
      final norm = (v - minW) / ySpan;
      return plotRect.bottom - norm * plotRect.height;
    }

    double mapX(int ts, int idx, int total) {
      if (tsSpan > 0) {
        return plotRect.left + ((ts - minTs) / tsSpan) * plotRect.width;
      }
      if (total <= 1) return plotRect.center.dx;
      return plotRect.left + (idx / (total - 1)) * plotRect.width;
    }

    // Draw 4 horizontal grid lines + Y labels
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    const gridSteps = 3;
    for (var i = 0; i <= gridSteps; i++) {
      final frac = i / gridSteps;
      final y = plotRect.bottom - frac * plotRect.height;
      canvas.drawLine(
        Offset(plotRect.left, y),
        Offset(plotRect.right, y),
        gridPaint,
      );
      final val = minW + frac * ySpan;
      final tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(1),
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(plotRect.left - tp.width - 6, y - tp.height / 2));
    }

    // Draw dashed Goal target line (Me Only mode)
    if (targetWeightKg != null) {
      final goalY = mapY(targetWeightKg!);
      final dashPaint = Paint()
        ..color = goalColor.withValues(alpha: 0.78)
        ..strokeWidth = 1.5;
      var x = plotRect.left;
      while (x < plotRect.right) {
        canvas.drawLine(
          Offset(x, goalY),
          Offset(math.min(x + 6, plotRect.right), goalY),
          dashPaint,
        );
        x += 11;
      }
      final goalTp = TextPainter(
        text: TextSpan(
          text: '$goalLabelPrefix ${_displayVal(targetWeightKg!).toStringAsFixed(1)}',
          style: TextStyle(
            color: goalColor,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      goalTp.paint(
        canvas,
        Offset(
          plotRect.right - goalTp.width - 2,
          math.max(plotRect.top, goalY - goalTp.height - 2),
        ),
      );
    }

    // Draw each smooth weight curve
    for (final series in seriesList) {
      if (series.points.isEmpty) continue;
      final offsets = <Offset>[
        for (var i = 0; i < series.points.length; i++)
          Offset(
            mapX(series.points[i].timestamp, i, series.points.length),
            mapY(series.points[i].weightKg),
          ),
      ];

      if (offsets.length >= 2) {
        final curvePath = _buildSmoothPath(offsets);

        // Soft gradient fill under curve when plotting a single member
        if (seriesList.length == 1) {
          final fillPath = Path.from(curvePath)
            ..lineTo(offsets.last.dx, plotRect.bottom)
            ..lineTo(offsets.first.dx, plotRect.bottom)
            ..close();
          final fillPaint = Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                series.color.withValues(alpha: 0.28),
                series.color.withValues(alpha: 0.0),
              ],
            ).createShader(plotRect);
          canvas.drawPath(fillPath, fillPaint);
        }

        final linePaint = Paint()
          ..color = series.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = series.isCurrentUser ? 3.0 : 2.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(curvePath, linePaint);
      }

      // Draw circular dots at each weigh-in point
      final dotOuterPaint = Paint()..color = series.color;
      final dotInnerPaint = Paint()..color = surfaceColor;
      for (var i = 0; i < offsets.length; i++) {
        final o = offsets[i];
        final isLast = i == offsets.length - 1;
        final radius = isLast
            ? (series.isCurrentUser ? 5.2 : 4.2)
            : (series.isCurrentUser ? 3.8 : 2.9);
        canvas.drawCircle(o, radius, dotOuterPaint);
        canvas.drawCircle(o, radius * 0.48, dotInnerPaint);
      }

      // Label latest weight above current user's final point
      if (series.isCurrentUser) {
        final lastO = offsets.last;
        final valText = _displayVal(series.latestWeightKg).toStringAsFixed(1);
        final valTp = TextPainter(
          text: TextSpan(
            text: valText,
            style: TextStyle(
              color: series.color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final labelX = (lastO.dx - valTp.width / 2).clamp(
          plotRect.left,
          plotRect.right - valTp.width,
        );
        final labelY = math.max(2.0, lastO.dy - valTp.height - 7);
        valTp.paint(canvas, Offset(labelX, labelY));
      }
    }

    // Draw X-axis start & end dates
    final sortedAll = [...allPoints]
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final firstDate = _shortDate(sortedAll.first.dateIso);
    final lastDate = _shortDate(sortedAll.last.dateIso);

    final startTp = TextPainter(
      text: TextSpan(
        text: firstDate,
        style: TextStyle(
          color: labelColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    startTp.paint(canvas, Offset(plotRect.left, plotRect.bottom + 6));

    if (lastDate != firstDate) {
      final endTp = TextPainter(
        text: TextSpan(
          text: lastDate,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      endTp.paint(
        canvas,
        Offset(plotRect.right - endTp.width, plotRect.bottom + 6),
      );
    }
  }

  /// Builds a smooth Catmull-Rom-style cubic Bézier curve through [pts].
  Path _buildSmoothPath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 2) {
      path.lineTo(pts[1].dx, pts[1].dy);
      return path;
    }
    const tension = 0.22;
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i > 0 ? pts[i - 1] : pts[i];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : pts[i + 1];

      final cp1 = Offset(
        p1.dx + (p2.dx - p0.dx) * tension,
        p1.dy + (p2.dy - p0.dy) * tension,
      );
      final cp2 = Offset(
        p2.dx - (p3.dx - p1.dx) * tension,
        p2.dy - (p3.dy - p1.dy) * tension,
      );
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _WeightCurvePainter oldDelegate) => true;
}
