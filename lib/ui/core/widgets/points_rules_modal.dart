import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';
import '../../../domain/models/member_stats.dart';
import '../l10n/app_strings.dart';
import '../theme/mizan_theme.dart';

class PointsRulesModal extends StatelessWidget {
  const PointsRulesModal({
    super.key,
    required this.locale,
    required this.stats,
  });

  final AppLocale locale;
  final MemberStats stats;

  static Future<void> show(
    BuildContext context, {
    required AppLocale locale,
    required MemberStats stats,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PointsRulesModal(locale: locale, stats: stats),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(locale);

    final rules = [
      (
        icon: Icons.track_changes_rounded,
        color: MizanColors.emerald,
        title: s.ruleGoalTitle,
        desc: s.ruleGoalDesc,
        badge: '+50',
      ),
      (
        icon: Icons.local_fire_department_rounded,
        color: MizanColors.teal,
        title: s.ruleCalorieTitle,
        desc: s.ruleCalorieDesc,
        badge: stats.hasActiveDoubleBoost ? '+20' : '+10',
      ),
      (
        icon: Icons.card_giftcard_rounded,
        color: MizanColors.championPurple,
        title: s.ruleRewardsTierTitle,
        desc: s.ruleRewardsTierDesc,
        badge: '+50..800',
      ),
      (
        icon: Icons.no_meals_rounded,
        color: MizanColors.rose,
        title: s.ruleOverCalFreeTitle,
        desc: s.ruleOverCalFreeDesc,
        badge: '-1',
      ),
      (
        icon: Icons.workspace_premium_rounded,
        color: MizanColors.goldLight,
        title: s.ruleMonthlyTitle,
        desc: s.ruleMonthlyDesc,
        badge: '+1',
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: MizanColors.borderMuted,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: MizanColors.emeraldLight,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.pointsInfoTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: MizanColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final rule in rules) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MizanColors.surfaceInset,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MizanColors.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: rule.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(rule.icon, color: rule.color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rule.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              rule.desc,
                              style: TextStyle(
                                color: MizanColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: rule.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          rule.badge,
                          style: TextStyle(
                            color: rule.color,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            fontFeatures: MizanTheme.tabularNumbers,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MizanColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: MizanColors.emerald.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.yourBreakdownTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _row(
                      s.goalPtsLabel,
                      '+${stats.goalProgressPoints}',
                      MizanColors.emeraldLight,
                    ),
                    _row(
                      s.caloriePtsLabel,
                      '+${stats.calorieDisciplinePoints}',
                      MizanColors.teal,
                    ),
                    _row(
                      s.rewardPtsLabel,
                      '+${stats.achievementRewardPoints}',
                      MizanColors.championPurple,
                    ),
                    if (stats.adminPointsAdjustment != 0)
                      _row(
                        s.adminAdjLabel,
                        '${stats.adminPointsAdjustment > 0 ? '+' : ''}${stats.adminPointsAdjustment}',
                        MizanColors.goldLight,
                      ),
                    const Divider(height: 18),
                    _row(
                      s.netPtsLabel,
                      '${stats.totalPoints} ${s.ptsUnit}',
                      MizanColors.goldLight,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, Color valueColor, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? MizanColors.textPrimary : MizanColors.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontSize: bold ? 14 : 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontSize: bold ? 16 : 13,
              fontFeatures: MizanTheme.tabularNumbers,
            ),
          ),
        ],
      ),
    );
  }
}
