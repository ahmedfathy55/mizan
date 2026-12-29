import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';
import '../l10n/app_strings.dart';
import '../l10n/motivation_messages.dart';
import '../theme/mizan_theme.dart';

class CelebrationDialog extends StatefulWidget {
  const CelebrationDialog({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    this.highlightPill,
    this.rankBannerText,
    this.rivalHintText,
  });

  final IconData icon;
  final Color accentColor;
  final String badgeText;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String? highlightPill;
  final String? rankBannerText;
  final String? rivalHintText;

  static Future<void> showWelcomeToChampionship(
    BuildContext context, {
    required AppLocale locale,
    required Sex sex,
    required String memberName,
    required String groupName,
    required int dailyCalories,
    required double targetWeightKg,
  }) {
    final s = AppStrings(locale);
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CelebrationDialog(
        icon: Icons.emoji_events_rounded,
        accentColor: MizanColors.goldLight,
        badgeText: s.welcomeChampBadge,
        title: MotivationMessages.welcomeTitle(
          locale: locale,
          sex: sex,
          groupName: groupName,
        ),
        subtitle: MotivationMessages.welcomeBody(
          locale: locale,
          sex: sex,
          memberName: memberName,
          targetKg: targetWeightKg,
          dailyCals: dailyCalories,
        ),
        highlightPill:
            '$dailyCalories ${s.kcalUnit} · ${targetWeightKg.toStringAsFixed(1)} kg',
        buttonLabel: MotivationMessages.welcomeButton(
          locale: locale,
          sex: sex,
        ),
      ),
    );
  }

  static Future<void> showWeightLossCelebration(
    BuildContext context, {
    required AppLocale locale,
    required Sex sex,
    required double lostKg,
    required double newWeightKg,
    required int goalPercent,
    required int messageIndex,
    int? oldRank,
    int? newRank,
    String? aheadRivalName,
    int? aheadRivalRank,
    int? pointsGapToAhead,
  }) {
    final s = AppStrings(locale);
    final copy = MotivationMessages.pickWeightLossMessage(
      locale: locale,
      sex: sex,
      lostKg: lostKg,
      newWeightKg: newWeightKg,
      goalPercent: goalPercent,
      index: messageIndex,
    );

    String? rankBanner;
    if (oldRank != null && newRank != null && newRank < oldRank) {
      rankBanner = MotivationMessages.rankUpMessage(
        locale: locale,
        sex: sex,
        oldRank: oldRank,
        newRank: newRank,
      );
    }

    String? rivalHint;
    if (rankBanner == null &&
        aheadRivalName != null &&
        aheadRivalRank != null &&
        pointsGapToAhead != null &&
        pointsGapToAhead > 0) {
      rivalHint = MotivationMessages.closeToRivalHint(
        locale: locale,
        sex: sex,
        rivalName: aheadRivalName,
        rivalRank: aheadRivalRank,
        pointsGap: pointsGapToAhead,
      );
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CelebrationDialog(
        icon: rankBanner != null
            ? Icons.workspace_premium_rounded
            : Icons.celebration_rounded,
        accentColor: rankBanner != null
            ? MizanColors.goldLight
            : MizanColors.emeraldLight,
        badgeText: '-${lostKg.toStringAsFixed(1)} kg 🎉',
        title: copy.title,
        subtitle: copy.body,
        highlightPill: '$goalPercent% ${s.goalAchieved}',
        rankBannerText: rankBanner,
        rivalHintText: rivalHint,
        buttonLabel: copy.button,
      ),
    );
  }

  @override
  State<CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<CelebrationDialog>
    with TickerProviderStateMixin {
  late final AnimationController _confettiCtrl;
  late final AnimationController _popCtrl;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();

    final rng = math.Random(42);
    final palette = [
      MizanColors.emeraldLight,
      MizanColors.goldLight,
      MizanColors.sky,
      MizanColors.rose,
      MizanColors.championPurple,
      MizanColors.teal,
    ];
    _pieces = List.generate(42, (i) {
      return _ConfettiPiece(
        x: rng.nextDouble(),
        yOffset: rng.nextDouble(),
        speed: 0.55 + rng.nextDouble() * 0.75,
        size: 5 + rng.nextDouble() * 6,
        swayAmp: 0.02 + rng.nextDouble() * 0.04,
        swayFreq: 2 + rng.nextDouble() * 3,
        rotationSpeed: (rng.nextDouble() - 0.5) * 8,
        color: palette[i % palette.length],
        isCircle: i % 3 == 0,
      );
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final popScale = CurvedAnimation(
      parent: _popCtrl,
      curve: Curves.elasticOut,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: MizanColors.isDark
                    ? const [Color(0xFF102A24), Color(0xFF131D2E)]
                    : const [Color(0xFFE7F9F1), Color(0xFFFFFBEB)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: widget.accentColor.withValues(alpha: 0.65),
                width: 1.6,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _confettiCtrl,
                      builder: (context, child) => CustomPaint(
                        painter: _ConfettiPainter(
                          pieces: _pieces,
                          progress: _confettiCtrl.value,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ScaleTransition(
                          scale: popScale,
                          child: Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  widget.accentColor,
                                  MizanColors.emerald,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.accentColor.withValues(
                                    alpha: 0.42,
                                  ),
                                  blurRadius: 22,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.icon,
                              size: 40,
                              color: MizanColors.onAccent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: widget.accentColor.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            widget.badgeText,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: widget.accentColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: MizanColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      if (widget.rankBannerText != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: MizanColors.goldSoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: MizanColors.gold.withValues(alpha: 0.7),
                              width: 1.3,
                            ),
                          ),
                          child: Text(
                            widget.rankBannerText!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: MizanColors.goldLight,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                      if (widget.rivalHintText != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: MizanColors.sky.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: MizanColors.sky.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            widget.rivalHintText!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: MizanColors.sky,
                            ),
                          ),
                        ),
                      ],
                      if (widget.highlightPill != null) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: MizanColors.surface.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: MizanColors.borderSubtle,
                              ),
                            ),
                            child: Text(
                              widget.highlightPill!,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: MizanColors.textPrimary,
                                fontFeatures: MizanTheme.tabularNumbers,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.accentColor,
                          foregroundColor: MizanColors.onAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          widget.buttonLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.x,
    required this.yOffset,
    required this.speed,
    required this.size,
    required this.swayAmp,
    required this.swayFreq,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });

  final double x;
  final double yOffset;
  final double speed;
  final double size;
  final double swayAmp;
  final double swayFreq;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.pieces, required this.progress});

  final List<_ConfettiPiece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final t = (progress * p.speed + p.yOffset) % 1.0;
      final dx =
          (p.x + math.sin(t * math.pi * 2 * p.swayFreq) * p.swayAmp) *
          size.width;
      final dy = -12 + t * (size.height + 24);
      final alpha = (1.0 - (t * 0.35)).clamp(0.2, 0.88);
      final paint = Paint()..color = p.color.withValues(alpha: alpha);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(t * math.pi * 2 * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.48, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.15,
              height: p.size * 0.58,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
