import 'dart:math' as math;

import '../models/calorie_profile.dart';
import '../models/daily_meal_template.dart';
import '../models/enums.dart';
import '../models/log_entry.dart';
import '../models/member_profile.dart';
import '../models/member_stats.dart';
import 'calorie_calculator.dart';

class MonthlyWeighInStatus {
  const MonthlyWeighInStatus({
    required this.weighInDay,
    required this.nextWeighInDateIso,
    required this.daysUntilNext,
    required this.isDueToday,
    required this.isUpcomingSoon,
    required this.isOverdue,
    required this.completedThisCycle,
  });

  final int weighInDay;
  final String nextWeighInDateIso;
  final int daysUntilNext;
  final bool isDueToday;
  final bool isUpcomingSoon;
  final bool isOverdue;
  final bool completedThisCycle;

  bool get needsAction => (isDueToday || isOverdue) && !completedThisCycle;
}

class StatsCalculator {
  const StatsCalculator._();

  static const int baseAnnualFreeDays = 30;
  static const int defaultViolationsPerFreeDay = 3; // kept for legacy JSON only
  static const int maxDailyMealTemplates = 5;

  // Positive-motivation unified scoring system
  static const int pointsPerGoalPercent = 50; // +50 pts per 1% weight goal
  static const int dailyCalorieBonusPts = 10; // +10 pts per compliant day (×2 during Gold boost)

  static const List<DailyMealTemplate> defaultDailyMealTemplates = [
    DailyMealTemplate(
      id: 'tpl_breakfast',
      name: 'Breakfast',
      nameAr: 'فطار',
      calories: 350,
    ),
    DailyMealTemplate(
      id: 'tpl_lunch',
      name: 'Lunch',
      nameAr: 'غداء',
      calories: 550,
    ),
    DailyMealTemplate(
      id: 'tpl_dinner',
      name: 'Dinner',
      nameAr: 'عشاء',
      calories: 400,
    ),
  ];

  static double roundOne(double value) => (value * 10).round() / 10;

  static String formatDateIso(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String todayIso([DateTime? now]) => formatDateIso(now ?? DateTime.now());

  static String currentMonthYm([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
  }

  static String nextMonthYm(String ym) {
    final parts = ym.split('-');
    if (parts.length != 2) return currentMonthYm();
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (y == null || m == null) return currentMonthYm();
    if (m == 12) return '${y + 1}-01';
    return '$y-${(m + 1).toString().padLeft(2, '0')}';
  }

  static int daysLeftInCurrentMonth([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final lastDay = DateTime(dt.year, dt.month + 1, 0).day;
    return math.max(0, lastDay - dt.day);
  }

  static String formatWeight(double kgValue, WeightUnit unit) {
    final converted = unit == WeightUnit.lb ? kgValue * 2.20462 : kgValue;
    return '${roundOne(converted).toStringAsFixed(1)} ${unit.name}';
  }

  static List<DailyMealTemplate> resolveMemberMealTemplates(
    MemberProfile member,
  ) {
    return member.dailyMealTemplates ?? defaultDailyMealTemplates;
  }

  static MemberProfile recomputeMemberDerivedFields(
    MemberProfile member, {
    int violationsPerFreeDay = defaultViolationsPerFreeDay,
  }) {
    final sortedAsc = [...member.logs]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    var lastWeight = member.startWeight;
    var manualFreeDaysUsed = 0;
    var bonusDaysWon = member.bonusDaysWon;

    final bonusLogs =
        sortedAsc.where((l) => l.type == LogEntryType.bonusDay).length;
    if (bonusLogs > 0) {
      bonusDaysWon = bonusLogs;
    }

    final rebuiltLogs = <LogEntry>[];
    for (final entry in sortedAsc) {
      switch (entry.type) {
        case LogEntryType.weight:
          if (entry.weight != null) {
            final delta = roundOne(entry.weight! - lastWeight);
            lastWeight = entry.weight!;
            rebuiltLogs.add(entry.copyWith(delta: delta, pointsDelta: 0));
          } else {
            rebuiltLogs.add(entry);
          }
        case LogEntryType.freeDay:
          manualFreeDaysUsed += 1;
          rebuiltLogs.add(entry.copyWith(pointsDelta: 0));
        case LogEntryType.cheat:
          // Legacy entries ignored in the positive rewards model.
          break;
        case LogEntryType.bonusDay:
        case LogEntryType.meal:
        case LogEntryType.exercise:
          rebuiltLogs.add(entry.copyWith(pointsDelta: 0));
      }
    }

    final effectiveWeight =
        (member.adminWeightOverride != null &&
                member.adminWeightOverride!.isFinite)
            ? member.adminWeightOverride!
            : lastWeight;

    final overCalorieFreeDaysDeducted = countOverCaloriePenaltyDays(
      logs: rebuiltLogs,
      weightKg: effectiveWeight,
      profile: member.calorieProfile,
      todayDateIso: todayIso(),
      shieldedDates: member.shieldedDates,
    );

    final totalFreeDaysUsed = math.max(
      0,
      manualFreeDaysUsed +
          overCalorieFreeDaysDeducted -
          member.adminFreeDaysAdjustment,
    );

    rebuiltLogs.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return member.copyWith(
      monthlyWinsCount: math.max(0, member.monthlyWinsCount),
      currentWeight: roundOne(effectiveWeight),
      manualFreeDaysUsed: manualFreeDaysUsed,
      autoFreeDaysDeducted: 0,
      freeDaysUsed: totalFreeDaysUsed,
      bonusDaysWon: bonusDaysWon,
      annualFreeDaysTotal:
          baseAnnualFreeDays + bonusDaysWon + member.rewardFreeDaysEarned,
      dailyMealTemplates:
          member.dailyMealTemplates ?? defaultDailyMealTemplates,
      logs: rebuiltLogs,
    );
  }

  static MemberStats computeMemberStats(
    MemberProfile member, {
    int violationsPerFreeDay = defaultViolationsPerFreeDay,
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final todayDateIso = formatDateIso(currentTime);
    final sortedAsc = [...member.logs]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    var manualFreeDaysUsed = 0;
    var weightLogCount = 0;
    var workoutCount = 0;
    var totalBurnedCalories = 0;
    var maxSingleWorkoutBurn = 0;
    double? latestWeightDelta;
    final uniqueActiveDays = <String>{};
    final uniqueWorkoutDaySet = <String>{};
    final manualFreeDayDates = <String>{};
    final shieldedSet = member.shieldedDates.toSet();
    final dailyTotals = <String, _DailyCalorieBucket>{};

    for (final entry in sortedAsc) {
      if (entry.type == LogEntryType.cheat) continue;
      uniqueActiveDays.add(entry.date);
      switch (entry.type) {
        case LogEntryType.weight:
          weightLogCount += 1;
          if (entry.delta != null) {
            latestWeightDelta = entry.delta;
          }
        case LogEntryType.freeDay:
          manualFreeDaysUsed += 1;
          manualFreeDayDates.add(entry.date);
        case LogEntryType.meal:
          final bucket =
              dailyTotals.putIfAbsent(entry.date, _DailyCalorieBucket.new);
          bucket.consumed += entry.calories ?? 0;
          bucket.hasMeal = true;
        case LogEntryType.exercise:
          final burned = entry.burnedCalories ?? 0;
          workoutCount += 1;
          totalBurnedCalories += burned;
          if (burned > maxSingleWorkoutBurn) maxSingleWorkoutBurn = burned;
          uniqueWorkoutDaySet.add(entry.date);
          final bucket =
              dailyTotals.putIfAbsent(entry.date, _DailyCalorieBucket.new);
          bucket.burned += burned;
        case LogEntryType.bonusDay:
        case LogEntryType.cheat:
          break;
      }
    }

    final dailyTarget = CalorieCalculator.calculateDailyCalories(
      member.currentWeight,
      member.calorieProfile,
    );
    final hasActiveDoubleBoost =
        member.doubleCalorieBoostUntil != null &&
        member.doubleCalorieBoostUntil!.compareTo(todayDateIso) >= 0;

    var compliantDaysCount = 0;
    var overCalorieFreeDaysDeducted = 0;
    dailyTotals.forEach((dateIso, day) {
      if (day.hasMeal && (day.consumed - day.burned) <= dailyTarget) {
        compliantDaysCount += 1;
      }
      // Finished past day exceeding daily calorie target with zero exercise
      // (and not a manual Free Day or shielded day) auto-deducts 1 Free Day.
      if (dateIso.compareTo(todayDateIso) < 0 &&
          day.hasMeal &&
          day.burned == 0 &&
          day.consumed > dailyTarget &&
          !manualFreeDayDates.contains(dateIso) &&
          !shieldedSet.contains(dateIso)) {
        overCalorieFreeDaysDeducted += 1;
      }
    });

    final totalToLose =
        math.max(0.1, roundOne(member.startWeight - member.targetWeight));
    final weightLost =
        math.max(0.0, roundOne(member.startWeight - member.currentWeight));
    final goalPercent =
        ((weightLost / totalToLose) * 100).round().clamp(0, 100).toInt();

    final goalProgressPoints = goalPercent * pointsPerGoalPercent;
    final perDayCaloriePts =
        hasActiveDoubleBoost ? dailyCalorieBonusPts * 2 : dailyCalorieBonusPts;
    final calorieDisciplinePoints = compliantDaysCount * perDayCaloriePts;
    final achievementRewardPoints = member.rewardPointsEarned;

    final progressPoints =
        goalProgressPoints +
        calorieDisciplinePoints +
        achievementRewardPoints +
        math.max<int>(0, member.adminPointsAdjustment);
    final totalPoints = math.max<int>(
      0,
      goalProgressPoints +
          calorieDisciplinePoints +
          achievementRewardPoints +
          member.adminPointsAdjustment,
    );

    final freeDaysRemaining = math.max<int>(
      0,
      member.annualFreeDaysTotal -
          manualFreeDaysUsed -
          overCalorieFreeDaysDeducted +
          member.adminFreeDaysAdjustment,
    );

    final joinedDate = DateTime.tryParse(member.joinedAt);
    final daysSinceJoin = joinedDate != null
        ? math.max(1, currentTime.difference(joinedDate).inDays)
        : 1;
    final loggingStreakDays = math.max(
      uniqueActiveDays.length,
      weightLogCount >= 4
          ? math.min(daysSinceJoin, uniqueActiveDays.length * 4)
          : uniqueActiveDays.length,
    );

    const championIds = {
      'monthly_champion',
      'record_holder',
      'annual_legend',
      'perfect_finish',
      'streak_90',
      'iron_athlete_50',
      'inferno_burn_25k',
    };
    final hasLegendaryAura =
        member.claimedTrophyIds.any(championIds.contains) ||
        member.isMonthlyChampion ||
        member.isRecordHolder;

    return MemberStats(
      goalProgressPoints: goalProgressPoints,
      calorieDisciplinePoints: calorieDisciplinePoints,
      compliantDaysCount: compliantDaysCount,
      achievementRewardPoints: achievementRewardPoints,
      progressPoints: progressPoints,
      adminPointsAdjustment: member.adminPointsAdjustment,
      totalPoints: totalPoints,
      weightLost: weightLost,
      totalToLose: totalToLose,
      goalPercent: goalPercent,
      overCalorieFreeDaysDeducted: overCalorieFreeDaysDeducted,
      manualFreeDaysUsed: manualFreeDaysUsed,
      freeDaysRemaining: freeDaysRemaining,
      loggingStreakDays: loggingStreakDays,
      weightLogCount: weightLogCount,
      workoutCount: workoutCount,
      totalBurnedCalories: totalBurnedCalories,
      maxSingleWorkoutBurn: maxSingleWorkoutBurn,
      uniqueWorkoutDays: uniqueWorkoutDaySet.length,
      hasActiveDoubleBoost: hasActiveDoubleBoost,
      hasLegendaryAura: hasLegendaryAura,
      latestWeightDelta: latestWeightDelta,
    );
  }

  /// Counts completed past days (`date < todayDateIso`) where the member
  /// logged meals exceeding their daily calorie target with zero exercise,
  /// without using a manual Free Day, and without activating a Calorie Shield.
  static int countOverCaloriePenaltyDays({
    required List<LogEntry> logs,
    required double weightKg,
    required CalorieProfile profile,
    required String todayDateIso,
    List<String> shieldedDates = const [],
  }) {
    final dailyTarget = CalorieCalculator.calculateDailyCalories(
      weightKg,
      profile,
    );
    final manualFreeDates = logs
        .where((e) => e.type == LogEntryType.freeDay)
        .map((e) => e.date)
        .toSet();
    final shieldedSet = shieldedDates.toSet();
    final buckets = <String, _DailyCalorieBucket>{};

    for (final entry in logs) {
      if (entry.date.compareTo(todayDateIso) >= 0) continue;
      if (entry.type == LogEntryType.meal) {
        final b = buckets.putIfAbsent(entry.date, _DailyCalorieBucket.new);
        b.consumed += entry.calories ?? 0;
        b.hasMeal = true;
      } else if (entry.type == LogEntryType.exercise) {
        final b = buckets.putIfAbsent(entry.date, _DailyCalorieBucket.new);
        b.burned += entry.burnedCalories ?? 0;
      }
    }

    var count = 0;
    buckets.forEach((dateIso, day) {
      if (day.hasMeal &&
          day.burned == 0 &&
          day.consumed > dailyTarget &&
          !manualFreeDates.contains(dateIso) &&
          !shieldedSet.contains(dateIso)) {
        count += 1;
      }
    });
    return count;
  }

  /// Strictly revokes `isMonthlyChampion` from ALL members before assigning it
  /// ONLY to [targetId]. Never allows two holders simultaneously.
  static ({List<MemberProfile> members, String? monthlyChampionId})
  enforceSingleMonthlyChampion(List<MemberProfile> members, String? targetId) {
    final validTarget =
        (targetId != null && members.any((m) => m.id == targetId))
            ? targetId
            : null;
    final normalized = members
        .map(
          (m) => m.copyWith(
            isMonthlyChampion: validTarget != null && m.id == validTarget,
          ),
        )
        .toList();
    return (members: normalized, monthlyChampionId: validTarget);
  }

  /// Exclusive cumulative title helper: awards `isRecordHolder` strictly to the
  /// single member with the HIGHEST `monthlyWinsCount` (> 0).
  static ({List<MemberProfile> members, String? recordHolderId})
  recomputeRecordHolder(
    List<MemberProfile> members,
    String? currentHolderId, {
    String? preferredWinnerId,
  }) {
    var maxWins = 0;
    for (final m in members) {
      if (m.monthlyWinsCount > maxWins) {
        maxWins = m.monthlyWinsCount;
      }
    }
    if (maxWins <= 0) {
      return (
        members: members.map((m) => m.copyWith(isRecordHolder: false)).toList(),
        recordHolderId: null,
      );
    }

    final leaders = members.where((m) => m.monthlyWinsCount == maxWins).toList();
    final String chosenId;
    if (leaders.length == 1) {
      chosenId = leaders.first.id;
    } else if (preferredWinnerId != null &&
        leaders.any((m) => m.id == preferredWinnerId)) {
      chosenId = preferredWinnerId;
    } else if (currentHolderId != null &&
        leaders.any((m) => m.id == currentHolderId)) {
      chosenId = currentHolderId;
    } else {
      chosenId = leaders.first.id;
    }

    return (
      members: members
          .map((m) => m.copyWith(isRecordHolder: m.id == chosenId))
          .toList(),
      recordHolderId: chosenId,
    );
  }

  /// Computes the member's monthly weigh-in reminder status based on the group's
  /// configured [weighInDay] (1..28).
  static MonthlyWeighInStatus computeMonthlyWeighInStatus(
    MemberProfile member, {
    required int weighInDay,
    DateTime? now,
  }) {
    final dt = now ?? DateTime.now();
    final today = DateTime(dt.year, dt.month, dt.day);
    final safeDay = weighInDay.clamp(1, 28);
    final thisMonthTarget = DateTime(today.year, today.month, safeDay);
    final thisMonthTargetIso = formatDateIso(thisMonthTarget);

    final hasLoggedOnOrAfterTarget = member.logs.any(
      (l) =>
          l.type == LogEntryType.weight &&
          l.date.compareTo(thisMonthTargetIso) >= 0,
    );

    final isDueToday = today.day == safeDay;
    final isPastTargetThisMonth = today.isAfter(thisMonthTarget);
    final isOverdue = isPastTargetThisMonth && !hasLoggedOnOrAfterTarget;

    final DateTime nextDate;
    if (today.isBefore(thisMonthTarget)) {
      nextDate = thisMonthTarget;
    } else if (isDueToday && !hasLoggedOnOrAfterTarget) {
      nextDate = thisMonthTarget;
    } else {
      nextDate = DateTime(today.year, today.month + 1, safeDay);
    }

    final daysUntilNext = math.max(0, nextDate.difference(today).inDays);
    final isUpcomingSoon =
        !isDueToday && !isOverdue && daysUntilNext > 0 && daysUntilNext <= 3;

    return MonthlyWeighInStatus(
      weighInDay: safeDay,
      nextWeighInDateIso: formatDateIso(nextDate),
      daysUntilNext: daysUntilNext,
      isDueToday: isDueToday,
      isUpcomingSoon: isUpcomingSoon,
      isOverdue: isOverdue,
      completedThisCycle:
          (isDueToday || isPastTargetThisMonth) && hasLoggedOnOrAfterTarget,
    );
  }

  /// Ensures strictly 1 designated Group Admin (`isAdmin`) exists in the group.
  static List<MemberProfile> ensureSingleAdmin(List<MemberProfile> members) {
    var adminAssigned = false;
    final result = <MemberProfile>[];
    for (final m in members) {
      if (m.isAdmin && !adminAssigned) {
        adminAssigned = true;
        result.add(m);
      } else {
        result.add(m.copyWith(isAdmin: false));
      }
    }
    if (!adminAssigned && result.isNotEmpty) {
      result[0] = result[0].copyWith(isAdmin: true);
    }
    return result;
  }
}

class _DailyCalorieBucket {
  int consumed = 0;
  int burned = 0;
  bool hasMeal = false;
}
