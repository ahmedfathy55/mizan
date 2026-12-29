import 'dart:math' as math;

import '../models/enums.dart';
import '../models/group_state.dart';
import '../models/member_profile.dart';
import '../models/member_stats.dart';
import '../models/trophy_definition.dart';

class TrophyEngine {
  const TrophyEngine._();

  static const List<BadgeTier> tierOrder = [
    BadgeTier.champion,
    BadgeTier.gold,
    BadgeTier.silver,
    BadgeTier.bronze,
  ];

  static final List<TrophyDefinition> definitions = [
    // ===== CHAMPIONS TIER (Legendary & Exclusive: +800 pts +2 Free Days + Aura + Custom Title) =====
    TrophyDefinition(
      id: TrophyId.monthlyChampion,
      tier: BadgeTier.champion,
      exclusive: true,
      isEarned: (m, _, g) =>
          m.isMonthlyChampion && g.monthlyChampionId == m.id,
      progressValue: (m, _, g) =>
          (m.isMonthlyChampion && g.monthlyChampionId == m.id) ? 100 : 0,
      progressLabel: (m, _, g, locale) {
        if (m.isMonthlyChampion && g.monthlyChampionId == m.id) {
          final count = math.max(1, m.monthlyWinsCount);
          return locale == AppLocale.ar
              ? 'بطل الشهر ×$count'
              : 'Champion ×$count';
        }
        if (m.monthlyWinsCount > 0) return '×${m.monthlyWinsCount}';
        return locale == AppLocale.ar ? 'حصري لشخص واحد' : '1 holder only';
      },
    ),
    TrophyDefinition(
      id: TrophyId.recordHolder,
      tier: BadgeTier.champion,
      exclusive: true,
      isEarned: (m, _, g) =>
          m.isRecordHolder &&
          g.recordHolderId == m.id &&
          m.monthlyWinsCount > 0,
      progressValue: (m, _, g) {
        var topWins = 0;
        for (final member in g.members) {
          if (member.monthlyWinsCount > topWins) {
            topWins = member.monthlyWinsCount;
          }
        }
        if (topWins <= 0) return 0;
        if (m.isRecordHolder && g.recordHolderId == m.id) return 100;
        return math.min(99, ((m.monthlyWinsCount / topWins) * 100).round());
      },
      progressLabel: (m, _, g, locale) {
        var topWins = 0;
        for (final member in g.members) {
          if (member.monthlyWinsCount > topWins) {
            topWins = member.monthlyWinsCount;
          }
        }
        if (topWins <= 0) {
          return locale == AppLocale.ar
              ? 'بانتظار أول بطل'
              : 'Awaiting first win';
        }
        return '×${m.monthlyWinsCount} / $topWins';
      },
    ),
    TrophyDefinition(
      id: TrophyId.annualLegend,
      tier: BadgeTier.champion,
      exclusive: true,
      isEarned: (m, _, g) => g.annualLegendId == m.id,
      progressValue: (m, _, g) => g.annualLegendId == m.id ? 100 : 0,
      progressLabel: (m, _, g, locale) => g.annualLegendId == m.id
          ? (locale == AppLocale.ar ? 'حامل اللقب الحالي' : 'Current holder')
          : (locale == AppLocale.ar ? 'حصري لشخص واحد' : '1 holder only'),
    ),
    TrophyDefinition(
      id: TrophyId.perfectFinish,
      tier: BadgeTier.champion,
      isEarned: (_, s, __) => s.goalPercent >= 100,
      progressValue: (_, s, __) => math.min(100, s.goalPercent),
      progressLabel: (_, s, __, ___) => '${s.goalPercent}% / 100%',
    ),
    TrophyDefinition(
      id: TrophyId.streak90,
      tier: BadgeTier.champion,
      isEarned: (_, s, __) => s.loggingStreakDays >= 90,
      progressValue: (_, s, __) =>
          math.min(100, ((s.loggingStreakDays / 90) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(90, s.loggingStreakDays);
        return locale == AppLocale.ar ? '$d / 90 يوم' : '$d / 90 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.ironAthlete50,
      tier: BadgeTier.champion,
      isWorkout: true,
      isEarned: (_, s, __) => s.workoutCount >= 50,
      progressValue: (_, s, __) =>
          math.min(100, ((s.workoutCount / 50) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final c = math.min(50, s.workoutCount);
        return locale == AppLocale.ar ? '$c / 50 تمرين' : '$c / 50 workouts';
      },
    ),
    TrophyDefinition(
      id: TrophyId.infernoBurn25k,
      tier: BadgeTier.champion,
      isWorkout: true,
      isEarned: (_, s, __) => s.totalBurnedCalories >= 25000,
      progressValue: (_, s, __) =>
          math.min(100, ((s.totalBurnedCalories / 25000) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(25000, s.totalBurnedCalories);
        return locale == AppLocale.ar ? '$b / 25000 سعرة' : '$b / 25,000 kcal';
      },
    ),

    // ===== GOLD TIER (Rare: +400 pts +1 Free Day + 7-Day ×2 Calorie Boost) =====
    TrophyDefinition(
      id: TrophyId.goalCrusher,
      tier: BadgeTier.gold,
      isEarned: (_, s, __) => s.goalPercent >= 50,
      progressValue: (_, s, __) =>
          math.min(100, ((s.goalPercent / 50) * 100).round()),
      progressLabel: (_, s, __, ___) => '${math.min(100, s.goalPercent)}% / 50%',
    ),
    TrophyDefinition(
      id: TrophyId.streak30,
      tier: BadgeTier.gold,
      isEarned: (_, s, __) => s.loggingStreakDays >= 30,
      progressValue: (_, s, __) =>
          math.min(100, ((s.loggingStreakDays / 30) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(30, s.loggingStreakDays);
        return locale == AppLocale.ar ? '$d / 30 يوم' : '$d / 30 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.cleanMonth,
      tier: BadgeTier.gold,
      isEarned: (_, s, __) => s.compliantDaysCount >= 30,
      progressValue: (_, s, __) =>
          math.min(100, ((s.compliantDaysCount / 30) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(30, s.compliantDaysCount);
        return locale == AppLocale.ar ? '$d / 30 يوم التزام' : '$d / 30 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.freeSpirit,
      tier: BadgeTier.gold,
      isEarned: (_, s, __) => s.freeDaysRemaining >= 25,
      progressValue: (_, s, __) =>
          math.min(100, ((s.freeDaysRemaining / 25) * 100).round()),
      progressLabel: (_, s, __, locale) => locale == AppLocale.ar
          ? '${s.freeDaysRemaining} يوم متبقٍ'
          : '${s.freeDaysRemaining} left',
    ),
    TrophyDefinition(
      id: TrophyId.centuryClub,
      tier: BadgeTier.gold,
      isEarned: (_, s, __) => s.progressPoints >= 1000,
      progressValue: (_, s, __) =>
          math.min(100, ((s.progressPoints / 1000) * 100).round()),
      progressLabel: (_, s, __, ___) =>
          '${math.min(1000, s.progressPoints)} / 1000 pts',
    ),
    TrophyDefinition(
      id: TrophyId.workoutMachine25,
      tier: BadgeTier.gold,
      isWorkout: true,
      isEarned: (_, s, __) => s.workoutCount >= 25,
      progressValue: (_, s, __) =>
          math.min(100, ((s.workoutCount / 25) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final c = math.min(25, s.workoutCount);
        return locale == AppLocale.ar ? '$c / 25 تمرين' : '$c / 25 workouts';
      },
    ),
    TrophyDefinition(
      id: TrophyId.burnTitan10k,
      tier: BadgeTier.gold,
      isWorkout: true,
      isEarned: (_, s, __) => s.totalBurnedCalories >= 10000,
      progressValue: (_, s, __) =>
          math.min(100, ((s.totalBurnedCalories / 10000) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(10000, s.totalBurnedCalories);
        return locale == AppLocale.ar ? '$b / 10000 سعرة' : '$b / 10,000 kcal';
      },
    ),
    TrophyDefinition(
      id: TrophyId.beastSession600,
      tier: BadgeTier.gold,
      isWorkout: true,
      isEarned: (_, s, __) => s.maxSingleWorkoutBurn >= 600,
      progressValue: (_, s, __) =>
          math.min(100, ((s.maxSingleWorkoutBurn / 600) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(600, s.maxSingleWorkoutBurn);
        return locale == AppLocale.ar ? '$b / 600 سعرة' : '$b / 600 kcal';
      },
    ),

    // ===== SILVER TIER (Uncommon: +150 pts + 1 Calorie Shield) =====
    TrophyDefinition(
      id: TrophyId.streak14,
      tier: BadgeTier.silver,
      isEarned: (_, s, __) => s.loggingStreakDays >= 14,
      progressValue: (_, s, __) =>
          math.min(100, ((s.loggingStreakDays / 14) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(14, s.loggingStreakDays);
        return locale == AppLocale.ar ? '$d / 14 يوم' : '$d / 14 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.goal5,
      tier: BadgeTier.silver,
      isEarned: (_, s, __) => s.goalPercent >= 5,
      progressValue: (_, s, __) =>
          math.min(100, ((s.goalPercent / 5) * 100).round()),
      progressLabel: (_, s, __, ___) => '${math.min(100, s.goalPercent)}% / 5%',
    ),
    TrophyDefinition(
      id: TrophyId.ironWill,
      tier: BadgeTier.silver,
      isEarned: (_, s, __) => s.compliantDaysCount >= 7,
      progressValue: (_, s, __) =>
          math.min(100, ((s.compliantDaysCount / 7) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(7, s.compliantDaysCount);
        return locale == AppLocale.ar ? '$d / 7 أيام التزام' : '$d / 7 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.workoutWarrior10,
      tier: BadgeTier.silver,
      isWorkout: true,
      isEarned: (_, s, __) => s.workoutCount >= 10,
      progressValue: (_, s, __) =>
          math.min(100, ((s.workoutCount / 10) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final c = math.min(10, s.workoutCount);
        return locale == AppLocale.ar ? '$c / 10 تمارين' : '$c / 10 workouts';
      },
    ),
    TrophyDefinition(
      id: TrophyId.burnMaster2500,
      tier: BadgeTier.silver,
      isWorkout: true,
      isEarned: (_, s, __) => s.totalBurnedCalories >= 2500,
      progressValue: (_, s, __) =>
          math.min(100, ((s.totalBurnedCalories / 2500) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(2500, s.totalBurnedCalories);
        return locale == AppLocale.ar ? '$b / 2500 سعرة' : '$b / 2,500 kcal';
      },
    ),
    TrophyDefinition(
      id: TrophyId.workoutDays5,
      tier: BadgeTier.silver,
      isWorkout: true,
      isEarned: (_, s, __) => s.uniqueWorkoutDays >= 5,
      progressValue: (_, s, __) =>
          math.min(100, ((s.uniqueWorkoutDays / 5) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(5, s.uniqueWorkoutDays);
        return locale == AppLocale.ar ? '$d / 5 أيام رياضة' : '$d / 5 days';
      },
    ),

    // ===== BRONZE TIER (Starter: +50 pts) =====
    TrophyDefinition(
      id: TrophyId.firstDrop,
      tier: BadgeTier.bronze,
      isEarned: (_, s, __) => s.weightLost >= 1.0,
      progressValue: (_, s, __) => math.min(100, (s.weightLost * 100).round()),
      progressLabel: (_, s, __, ___) =>
          '-${math.min(s.weightLost, 1.0).toStringAsFixed(1)} / 1.0 kg',
    ),
    TrophyDefinition(
      id: TrophyId.streak3,
      tier: BadgeTier.bronze,
      isEarned: (_, s, __) => s.loggingStreakDays >= 3,
      progressValue: (_, s, __) =>
          math.min(100, ((s.loggingStreakDays / 3) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final d = math.min(3, s.loggingStreakDays);
        return locale == AppLocale.ar ? '$d / 3 أيام' : '$d / 3 days';
      },
    ),
    TrophyDefinition(
      id: TrophyId.workoutStarter,
      tier: BadgeTier.bronze,
      isWorkout: true,
      isEarned: (_, s, __) => s.workoutCount >= 3,
      progressValue: (_, s, __) =>
          math.min(100, ((s.workoutCount / 3) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final c = math.min(3, s.workoutCount);
        return locale == AppLocale.ar ? '$c / 3 تمارين' : '$c / 3 workouts';
      },
    ),
    TrophyDefinition(
      id: TrophyId.calorieBurner500,
      tier: BadgeTier.bronze,
      isWorkout: true,
      isEarned: (_, s, __) => s.totalBurnedCalories >= 500,
      progressValue: (_, s, __) =>
          math.min(100, ((s.totalBurnedCalories / 500) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(500, s.totalBurnedCalories);
        return locale == AppLocale.ar ? '$b / 500 سعرة' : '$b / 500 kcal';
      },
    ),
    TrophyDefinition(
      id: TrophyId.singleSession300,
      tier: BadgeTier.bronze,
      isWorkout: true,
      isEarned: (_, s, __) => s.maxSingleWorkoutBurn >= 300,
      progressValue: (_, s, __) =>
          math.min(100, ((s.maxSingleWorkoutBurn / 300) * 100).round()),
      progressLabel: (_, s, __, locale) {
        final b = math.min(300, s.maxSingleWorkoutBurn);
        return locale == AppLocale.ar ? '$b / 300 سعرة' : '$b / 300 kcal';
      },
    ),
  ];

  static TrophyDefinition? findById(TrophyId id) {
    for (final d in definitions) {
      if (d.id == id) return d;
    }
    return null;
  }

  static List<EvaluatedTrophy> evaluateAll(
    MemberProfile member,
    MemberStats stats,
    GroupState group,
    AppLocale locale,
  ) {
    final claimedSet = member.claimedTrophyIds.toSet();
    return definitions
        .map(
          (def) => EvaluatedTrophy(
            definition: def,
            earned: def.isEarned(member, stats, group),
            claimed: claimedSet.contains(def.id.jsonValue),
            progress: def.progressValue(member, stats, group),
            progressText: def.progressLabel(member, stats, group, locale),
          ),
        )
        .toList();
  }

  static int countUnclaimedRewards(
    MemberProfile member,
    MemberStats stats,
    GroupState group,
  ) {
    final claimedSet = member.claimedTrophyIds.toSet();
    var count = 0;
    for (final def in definitions) {
      if (def.isEarned(member, stats, group) &&
          !claimedSet.contains(def.id.jsonValue)) {
        count += 1;
      }
    }
    return count;
  }

  static List<TrophyDefinition> getEarnedBadgesSorted(
    MemberProfile member,
    MemberStats stats,
    GroupState group,
  ) {
    final earned =
        definitions.where((def) => def.isEarned(member, stats, group)).toList();
    earned.sort(
      (a, b) => tierOrder.indexOf(a.tier).compareTo(tierOrder.indexOf(b.tier)),
    );
    return earned;
  }
}
