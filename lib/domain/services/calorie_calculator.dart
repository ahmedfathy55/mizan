import 'dart:math' as math;

import '../models/calorie_profile.dart';
import '../models/enums.dart';
import '../models/log_entry.dart';
import '../models/member_profile.dart';

class TodayMealsSummary {
  const TodayMealsSummary({
    required this.bmr,
    required this.tdee,
    required this.lossPace,
    required this.deficit,
    required this.dailyTarget,
    required this.safeMinimum,
    required this.isBelowSafeMin,
    required this.isBelowBmr,
    required this.showSafetyWarning,
    required this.consumedCalories,
    required this.burnedCalories,
    required this.netCalories,
    required this.adjustedTarget,
    required this.remainingCalories,
    required this.overByCalories,
    required this.withinDailyTarget,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalProtein,
    required this.todayMeals,
    required this.todayWorkouts,
  });

  final int bmr;
  final int tdee;
  final WeightLossPace lossPace;
  final int deficit;
  final int dailyTarget;
  final int safeMinimum;
  final bool isBelowSafeMin;
  final bool isBelowBmr;
  final bool showSafetyWarning;
  final int consumedCalories;
  final int burnedCalories;
  final int netCalories;
  final int adjustedTarget; // dailyTarget + burnedCalories
  final int remainingCalories;
  final int overByCalories;
  final bool withinDailyTarget;
  final double totalCarbs;
  final double totalFat;
  final double totalProtein;
  final List<LogEntry> todayMeals;
  final List<LogEntry> todayWorkouts;
}

class HealthyGoalSuggestion {
  const HealthyGoalSuggestion({
    required this.suggestedTargetWeightKg,
    required this.healthyMinWeightKg,
    required this.healthyMaxWeightKg,
    required this.suggestedPace,
    required this.dailyCalories,
    required this.bmr,
    required this.tdee,
    required this.estimatedWeeks,
  });

  final double suggestedTargetWeightKg;
  final double healthyMinWeightKg;
  final double healthyMaxWeightKg;
  final WeightLossPace suggestedPace;
  final int dailyCalories;
  final int bmr;
  final int tdee;
  final int estimatedWeeks;
}

class CalorieCalculator {
  const CalorieCalculator._();

  static const int maleSafeMinimum = 1500;
  static const int femaleSafeMinimum = 1200;

  static int getSafeMinimumCalories(Sex sex) =>
      sex == Sex.male ? maleSafeMinimum : femaleSafeMinimum;

  /// Exact Mifflin-St Jeor Equation:
  /// - Men BMR   = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) + 5
  /// - Women BMR = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) - 161
  static int calculateBmr(double weightKg, CalorieProfile profile) {
    final base = 10 * weightKg + 6.25 * profile.heightCm - 5 * profile.age;
    final raw = profile.sex == Sex.male ? base + 5 : base - 161;
    return math.max(800, raw.round());
  }

  static int calculateTdee(double weightKg, CalorieProfile profile) {
    final bmr = calculateBmr(weightKg, profile);
    return (bmr * profile.activityLevel.factor).round();
  }

  /// Daily Calorie Target = TDEE - Selected Deficit
  static int calculateDailyCalories(double weightKg, CalorieProfile profile) {
    final tdee = calculateTdee(weightKg, profile);
    return math.max(0, tdee - profile.lossPace.dailyDeficit);
  }

  /// Suggests a healthy target weight, safe deficit pace, and daily calorie
  /// budget based on sex, height, current weight, age, and activity level.
  /// Never recommends a pace that drops below the safety floor (1500 men /
  /// 1200 women) or below BMR.
  static HealthyGoalSuggestion suggestHealthyGoal({
    required double currentWeightKg,
    required Sex sex,
    required double heightCm,
    required int age,
    required ActivityLevel activityLevel,
  }) {
    final safeHeight = heightCm.clamp(120.0, 230.0);
    final safeWeight = currentWeightKg.clamp(35.0, 300.0);
    final safeAge = age.clamp(14, 90);
    final heightM = safeHeight / 100.0;
    final h2 = heightM * heightM;

    final healthyMin = ((19.0 * h2) * 10).round() / 10;
    final healthyMax = ((24.5 * h2) * 10).round() / 10;
    final idealBmi = sex == Sex.male ? 22.5 : 21.5;
    final idealWeight = ((idealBmi * h2) * 10).round() / 10;

    final double suggestedTarget;
    if (safeWeight > idealWeight + 1.5) {
      // Realistic milestone: ideal weight, or at most a 25kg first goal for very high start weights
      final floorGoal = math.max(idealWeight, safeWeight - 25.0);
      suggestedTarget = ((floorGoal.clamp(40.0, safeWeight - 1.0)) * 10).round() / 10;
    } else {
      // Already within or below ideal BMI -> gentle 2kg toning goal
      suggestedTarget =
          ((math.max(40.0, safeWeight - 2.0)) * 10).round() / 10;
    }

    final toLose = math.max(0.0, safeWeight - suggestedTarget);
    final baseProfile = CalorieProfile(
      sex: sex,
      heightCm: safeHeight,
      age: safeAge,
      activityLevel: activityLevel,
      lossPace: WeightLossPace.maintain,
    );
    final bmr = calculateBmr(safeWeight, baseProfile);
    final tdee = calculateTdee(safeWeight, baseProfile);
    final safeMin = getSafeMinimumCalories(sex);

    final List<WeightLossPace> candidates;
    if (toLose <= 3.0) {
      candidates = const [WeightLossPace.slow, WeightLossPace.maintain];
    } else if (toLose <= 12.0) {
      candidates = const [
        WeightLossPace.moderate,
        WeightLossPace.slow,
        WeightLossPace.maintain,
      ];
    } else {
      candidates = const [
        WeightLossPace.fast,
        WeightLossPace.moderate,
        WeightLossPace.slow,
        WeightLossPace.maintain,
      ];
    }

    var chosenPace = WeightLossPace.maintain;
    for (final pace in candidates) {
      final targetCal = tdee - pace.dailyDeficit;
      if (pace == WeightLossPace.maintain ||
          (targetCal >= safeMin && targetCal >= bmr)) {
        chosenPace = pace;
        break;
      }
    }

    final dailyCalories = math.max(0, tdee - chosenPace.dailyDeficit);
    final kgPerWeek = chosenPace.dailyDeficit / 1000.0; // 500 kcal/day -> 0.5 kg/wk
    final estimatedWeeks = (kgPerWeek > 0 && toLose > 0)
        ? (toLose / kgPerWeek).ceil()
        : 0;

    return HealthyGoalSuggestion(
      suggestedTargetWeightKg: suggestedTarget,
      healthyMinWeightKg: healthyMin,
      healthyMaxWeightKg: healthyMax,
      suggestedPace: chosenPace,
      dailyCalories: dailyCalories,
      bmr: bmr,
      tdee: tdee,
      estimatedWeeks: estimatedWeeks,
    );
  }

  static TodayMealsSummary getTodayMealsSummary(
    MemberProfile member,
    String todayIso,
  ) {
    final profile = member.calorieProfile;
    final bmr = calculateBmr(member.currentWeight, profile);
    final tdee = calculateTdee(member.currentWeight, profile);
    final deficit = profile.lossPace.dailyDeficit;
    final dailyTarget = math.max(0, tdee - deficit);
    final safeMinimum = getSafeMinimumCalories(profile.sex);
    final isBelowSafeMin = dailyTarget < safeMinimum;
    final isBelowBmr = dailyTarget < bmr;
    final showSafetyWarning =
        profile.lossPace != WeightLossPace.maintain &&
        (isBelowSafeMin || isBelowBmr);

    final todayMeals = member.logs
        .where((e) => e.type == LogEntryType.meal && e.date == todayIso)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final todayWorkouts = member.logs
        .where((e) => e.type == LogEntryType.exercise && e.date == todayIso)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    var consumedCalories = 0;
    var totalCarbs = 0.0;
    var totalFat = 0.0;
    var totalProtein = 0.0;

    for (final meal in todayMeals) {
      consumedCalories += meal.calories ?? 0;
      totalCarbs += meal.carbs ?? 0;
      totalFat += meal.fat ?? 0;
      totalProtein += meal.protein ?? 0;
    }

    var burnedCalories = 0;
    for (final workout in todayWorkouts) {
      burnedCalories += workout.burnedCalories ?? 0;
    }

    // Add burned exercise calories back to remaining daily calories.
    final adjustedTarget = dailyTarget + burnedCalories;
    final netCalories = math.max(0, consumedCalories - burnedCalories);
    final diff = adjustedTarget - consumedCalories;

    return TodayMealsSummary(
      bmr: bmr,
      tdee: tdee,
      lossPace: profile.lossPace,
      deficit: deficit,
      dailyTarget: dailyTarget,
      safeMinimum: safeMinimum,
      isBelowSafeMin: isBelowSafeMin,
      isBelowBmr: isBelowBmr,
      showSafetyWarning: showSafetyWarning,
      consumedCalories: consumedCalories,
      burnedCalories: burnedCalories,
      netCalories: netCalories,
      adjustedTarget: adjustedTarget,
      remainingCalories: math.max(0, diff),
      overByCalories: diff < 0 ? diff.abs() : 0,
      withinDailyTarget: diff >= 0,
      totalCarbs: (totalCarbs * 10).round() / 10,
      totalFat: (totalFat * 10).round() / 10,
      totalProtein: (totalProtein * 10).round() / 10,
      todayMeals: todayMeals,
      todayWorkouts: todayWorkouts,
    );
  }
}
