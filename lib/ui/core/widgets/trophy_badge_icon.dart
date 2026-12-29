import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';
import '../theme/mizan_theme.dart';

class TrophyBadgeIcon extends StatelessWidget {
  const TrophyBadgeIcon({
    super.key,
    required this.trophyId,
    required this.tier,
    required this.earned,
    this.size = 34,
  });

  final TrophyId trophyId;
  final BadgeTier tier;
  final bool earned;
  final double size;

  static IconData iconForTrophy(TrophyId id) => switch (id) {
    // Champions
    TrophyId.monthlyChampion => Icons.workspace_premium_rounded,
    TrophyId.recordHolder => Icons.emoji_events_rounded,
    TrophyId.annualLegend => Icons.auto_awesome_rounded,
    TrophyId.perfectFinish => Icons.verified_rounded,
    TrophyId.streak90 => Icons.whatshot_rounded,
    TrophyId.ironAthlete50 => Icons.fitness_center_rounded,
    TrophyId.infernoBurn25k => Icons.local_fire_department_rounded,
    // Gold
    TrophyId.goalCrusher => Icons.flag_rounded,
    TrophyId.streak30 => Icons.calendar_month_rounded,
    TrophyId.cleanMonth => Icons.shield_rounded,
    TrophyId.freeSpirit => Icons.beach_access_rounded,
    TrophyId.centuryClub => Icons.stars_rounded,
    TrophyId.workoutMachine25 => Icons.sports_gymnastics_rounded,
    TrophyId.burnTitan10k => Icons.fireplace_rounded,
    TrophyId.beastSession600 => Icons.flash_on_rounded,
    // Silver
    TrophyId.streak14 => Icons.bolt_rounded,
    TrophyId.goal5 => Icons.trending_down_rounded,
    TrophyId.ironWill => Icons.verified_user_rounded,
    TrophyId.workoutWarrior10 => Icons.directions_run_rounded,
    TrophyId.burnMaster2500 => Icons.whatshot_outlined,
    TrophyId.workoutDays5 => Icons.event_repeat_rounded,
    // Bronze
    TrophyId.firstDrop => Icons.water_drop_rounded,
    TrophyId.streak3 => Icons.local_fire_department_outlined,
    TrophyId.workoutStarter => Icons.sports_score_rounded,
    TrophyId.calorieBurner500 => Icons.speed_rounded,
    TrophyId.singleSession300 => Icons.timer_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final palette = TierPalette.forTier(tier);
    final fg = earned ? palette.foreground : MizanColors.textMuted;
    final bg = earned ? palette.background : MizanColors.surfaceInset;
    final border = earned ? palette.border : MizanColors.borderSubtle;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: border, width: earned ? 1.3 : 1),
        boxShadow: earned && tier == BadgeTier.champion
            ? [
                BoxShadow(
                  color: MizanColors.championPurple.withValues(alpha: 0.25),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Icon(iconForTrophy(trophyId), color: fg, size: size * 0.56),
    );
  }
}
