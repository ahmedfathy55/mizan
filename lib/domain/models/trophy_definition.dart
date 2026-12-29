import 'enums.dart';
import 'group_state.dart';
import 'member_profile.dart';
import 'member_stats.dart';

class TierRewardSpec {
  const TierRewardSpec({
    required this.bonusPoints,
    required this.bonusFreeDays,
    required this.calorieShields,
    required this.doubleBoostDays,
    required this.unlocksLegendaryAura,
    required this.unlocksCustomTitle,
  });

  final int bonusPoints;
  final int bonusFreeDays;
  final int calorieShields;
  final int doubleBoostDays;
  final bool unlocksLegendaryAura;
  final bool unlocksCustomTitle;

  static TierRewardSpec forTier(BadgeTier tier) => switch (tier) {
    BadgeTier.bronze => const TierRewardSpec(
      bonusPoints: 50,
      bonusFreeDays: 0,
      calorieShields: 0,
      doubleBoostDays: 0,
      unlocksLegendaryAura: false,
      unlocksCustomTitle: false,
    ),
    BadgeTier.silver => const TierRewardSpec(
      bonusPoints: 150,
      bonusFreeDays: 0,
      calorieShields: 1,
      doubleBoostDays: 0,
      unlocksLegendaryAura: false,
      unlocksCustomTitle: false,
    ),
    BadgeTier.gold => const TierRewardSpec(
      bonusPoints: 400,
      bonusFreeDays: 1,
      calorieShields: 0,
      doubleBoostDays: 7,
      unlocksLegendaryAura: false,
      unlocksCustomTitle: false,
    ),
    BadgeTier.champion => const TierRewardSpec(
      bonusPoints: 800,
      bonusFreeDays: 2,
      calorieShields: 0,
      doubleBoostDays: 0,
      unlocksLegendaryAura: true,
      unlocksCustomTitle: true,
    ),
  };
}

class TrophyDefinition {
  const TrophyDefinition({
    required this.id,
    required this.tier,
    this.exclusive = false,
    this.isWorkout = false,
    required this.isEarned,
    required this.progressValue,
    required this.progressLabel,
  });

  final TrophyId id;
  final BadgeTier tier;
  final bool exclusive;
  final bool isWorkout;
  final bool Function(MemberProfile member, MemberStats stats, GroupState group)
      isEarned;
  final int Function(MemberProfile member, MemberStats stats, GroupState group)
      progressValue;
  final String Function(
    MemberProfile member,
    MemberStats stats,
    GroupState group,
    AppLocale locale,
  ) progressLabel;

  TierRewardSpec get reward => TierRewardSpec.forTier(tier);
}

class EvaluatedTrophy {
  const EvaluatedTrophy({
    required this.definition,
    required this.earned,
    required this.claimed,
    required this.progress,
    required this.progressText,
  });

  final TrophyDefinition definition;
  final bool earned;
  final bool claimed;
  final int progress;
  final String progressText;

  bool get canClaim => earned && !claimed;
}
